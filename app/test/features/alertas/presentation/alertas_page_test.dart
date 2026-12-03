import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:queimada_zero/core/router/rotas.dart';
import 'package:queimada_zero/features/alertas/domain/entities/alerta_proximidade.dart';
import 'package:queimada_zero/features/alertas/presentation/pages/alerta_proximidade_page.dart';
import 'package:queimada_zero/features/alertas/presentation/pages/alertas_page.dart';
import 'package:queimada_zero/features/alertas/presentation/providers/alertas_providers.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/prioridade_foco.dart';
import 'package:queimada_zero/main.dart';

import '../fakes.dart';

final _novo = AlertaProximidade(
  focoId: 'novo',
  distanciaKm: 3.2,
  risco: NivelRisco.critico,
  recebidoEm: DateTime(2026, 11, 30, 14),
  local: 'Parque da Cidade',
  prioridade: NivelPrioridade.alta,
);

final _anterior = AlertaProximidade(
  focoId: 'anterior',
  distanciaKm: 7.5,
  risco: NivelRisco.moderado,
  recebidoEm: DateTime(2026, 11, 30, 12),
  local: 'Bairro anterior',
  visto: true,
  fumacaEstimada: true,
);

Future<void> _abrir(
  WidgetTester tester,
  AlertasEmMemoria fonte, {
  GoRouter? router,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [alertasLocalDataSourceProvider.overrideWithValue(fonte)],
      child: router == null
          ? const MaterialApp(home: AlertasPage())
          : MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

class _FonteComFalha extends AlertasEmMemoria {
  bool falhar = true;

  @override
  Future<List<AlertaProximidade>> lerAlertas() async {
    if (falhar) throw StateError('Falha de leitura');
    return super.lerAlertas();
  }
}

void main() {
  testWidgets('mostra o estado vazio dos alertas', (tester) async {
    await _abrir(tester, AlertasEmMemoria());
    expect(find.text('Nenhum alerta recebido'), findsOneWidget);
  });

  testWidgets('mostra alertas locais em ordem e com status', (tester) async {
    final fonte = AlertasEmMemoria()..alertas = [_anterior, _novo];
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _abrir(tester, fonte);

    expect(find.text('Histórico de alertas'), findsOneWidget);
    expect(find.text('Novo alerta'), findsOneWidget);
    expect(find.text('Visto'), findsOneWidget);
    expect(find.text('Distância: 3,2 km'), findsOneWidget);
    expect(find.text('Prioridade: Alta'), findsOneWidget);
    expect(find.text('Fumaça estimada a 7,5 km'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Parque da Cidade')).dy,
      lessThan(tester.getTopLeft(find.text('Bairro anterior')).dy),
    );
  });

  testWidgets('histórico funciona em largura de celular', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _abrir(tester, AlertasEmMemoria()..alertas = [_novo]);
    expect(find.text('Parque da Cidade'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('abre o detalhe e atualiza o status ao marcar como visto', (
    tester,
  ) async {
    final fonte = AlertasEmMemoria()..alertas = [_novo];
    final router = GoRouter(
      initialLocation: Rotas.alertas,
      routes: [
        GoRoute(path: Rotas.alertas, builder: (_, _) => const AlertasPage()),
        GoRoute(
          path: Rotas.alertaProximidade,
          builder: (_, state) =>
              AlertaProximidadePage(focoId: state.pathParameters['focoId']!),
        ),
      ],
    );
    addTearDown(router.dispose);
    await _abrir(tester, fonte, router: router);

    await tester.tap(find.text('Parque da Cidade'));
    await tester.pumpAndSettle();
    expect(find.text('Alerta de proximidade'), findsOneWidget);
    await tester.ensureVisible(find.text('Marcar como visto'));
    await tester.tap(find.text('Marcar como visto'));
    await tester.pumpAndSettle();
    expect(find.text('Histórico de alertas'), findsOneWidget);
    expect(find.text('Visto'), findsOneWidget);
    expect(fonte.alertas.single.visto, isTrue);
  });

  testWidgets('permite tentar novamente após falha de leitura', (tester) async {
    final fonte = _FonteComFalha()..alertas = [_novo];
    await _abrir(tester, fonte);
    expect(find.text('Tentar novamente'), findsOneWidget);
    fonte.falhar = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Parque da Cidade'), findsOneWidget);
  });
}
