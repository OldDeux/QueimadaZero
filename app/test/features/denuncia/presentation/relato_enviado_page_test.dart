import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:queimada_zero/core/router/rotas.dart';
import 'package:queimada_zero/core/theme/app_theme.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/relato_enviado_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/fila_relatos_providers.dart';
import 'package:queimada_zero/main.dart';

import '../fakes.dart';

final _relato = relatoPendente([4, 2, 9]);
final _agora = DateTime.now();

/// Fila que diz que está enviando, sem enviar nada.
class _EnviadorParado extends EnviadorFila {
  _EnviadorParado(this.enviando);

  final bool enviando;

  @override
  bool build() => enviando;
}

/// Abre a confirmação do [_relato]. Com [naFila], ele ainda espera envio.
Future<void> _abrir(
  WidgetTester tester, {
  required bool naFila,
  bool enviando = false,
}) async {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: Rotas.mapa,
    routes: [
      GoRoute(
        path: Rotas.relatoEnviado,
        builder: (_, state) => RelatoEnviadoPage(
          id: IdentificadorRelato(state.uri.queryParameters['id']!),
          relatadoEm: DateTime.parse(state.uri.queryParameters['em']!),
        ),
      ),
      GoRoute(
        path: Rotas.relatos,
        builder: (_, _) => const Scaffold(body: Text('Tela de relatos')),
      ),
      GoRoute(
        path: Rotas.mapa,
        builder: (_, _) => const Scaffold(body: Text('Tela do mapa')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        filaRelatosLocalDataSourceProvider.overrideWithValue(
          FilaEmMemoria(naFila ? [_relato] : []),
        ),
        enviadorFilaProvider.overrideWith(() => _EnviadorParado(enviando)),
      ],
      child: MaterialApp.router(theme: AppTheme.claro, routerConfig: router),
    ),
  );
  // Como no app: o mapa embaixo e a confirmação por cima.
  router.push(Rotas.relatoEnviadoDe(_relato.id.valor, _agora));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test('o protocolo sai do hash e é sempre o mesmo', () {
    const id = IdentificadorRelato('a1b2c3d4e5f6');
    final em = DateTime(2026, 12, 3, 14, 38);

    expect(id.protocolo(em), '#QZ-2026-A1B2C3');
    expect(id.protocolo(em), id.protocolo(em));
  });

  testWidgets('depois do envio, agradece e mostra o protocolo', (tester) async {
    await _abrir(tester, naFila: false);

    expect(find.text('RELATO ENVIADO'), findsOneWidget);
    expect(find.text('Obrigado por avisar!'), findsOneWidget);
    expect(find.textContaining('confirmado se bater'), findsOneWidget);
    expect(find.text('PROTOCOLO'), findsOneWidget);
    expect(find.text(_relato.id.protocolo(_agora)), findsOneWidget);
    expect(find.textContaining('Relatado hoje'), findsOneWidget);
  });

  testWidgets('sem internet, avisa que o relato ficou guardado', (
    tester,
  ) async {
    await _abrir(tester, naFila: true);

    expect(find.text('RELATO GUARDADO'), findsOneWidget);
    expect(find.textContaining('assim que houver internet'), findsOneWidget);
  });

  testWidgets('enquanto a fila envia, mostra que está enviando', (
    tester,
  ) async {
    await _abrir(tester, naFila: true, enviando: true);

    expect(find.text('ENVIANDO RELATO'), findsOneWidget);
  });

  testWidgets('"Acompanhar relato" abre Meus relatos', (tester) async {
    await _abrir(tester, naFila: false);

    await tester.ensureVisible(find.text('Acompanhar relato'));
    await tester.tap(find.text('Acompanhar relato'));
    await tester.pumpAndSettle();

    expect(find.text('Tela de relatos'), findsOneWidget);
  });

  testWidgets('"Voltar ao mapa" e o voltar do celular levam ao mapa', (
    tester,
  ) async {
    await _abrir(tester, naFila: false);
    await tester.ensureVisible(find.text('Voltar ao mapa'));
    await tester.tap(find.text('Voltar ao mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Tela do mapa'), findsOneWidget);

    await _abrir(tester, naFila: false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tela do mapa'), findsOneWidget);
  });

  testWidgets('cabe num celular de 320 px sem cortar', (tester) async {
    await _abrir(tester, naFila: true);
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Acompanhar relato', skipOffstage: false), findsOneWidget);
  });
}
