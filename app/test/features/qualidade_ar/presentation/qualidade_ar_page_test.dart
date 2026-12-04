import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/app.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/entities/qualidade_ar.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/repositories/qualidade_ar_repository.dart';
import 'package:queimada_zero/features/qualidade_ar/presentation/providers/qualidade_ar_providers.dart';
import 'package:queimada_zero/main.dart';

import '../../localizacao/fakes.dart';
import '../../usuario/fakes.dart';

final _medicao = DateTime.utc(2026, 12, 3, 17, 30);

QualidadeAr _qualidade(int indice, {bool doCache = false}) => QualidadeAr(
  indice: indice,
  pm25: 24.5,
  atualizadoEm: _medicao,
  doCache: doCache,
);

/// Repositório falso que devolve as respostas na ordem, uma por chamada.
class _RepositorioFalso implements QualidadeArRepository {
  _RepositorioFalso(this.respostas);

  final List<Result<QualidadeAr>> respostas;
  int chamadas = 0;

  @override
  Future<Result<QualidadeAr>> buscarAtual(Posicao posicao) async =>
      respostas[chamadas++ % respostas.length];
}

List<Override> _overrides(QualidadeArRepository repo) => [
  usuarioQueEntrou(),
  qualidadeArRepositoryProvider.overrideWithValue(repo),
  gpsDataSourceProvider.overrideWithValue(GpsFake()),
  preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
    PreferenciasFake(),
  ),
];

/// Abre o app e vai para a aba "Qualidade do ar".
Future<void> _abrirAba(WidgetTester tester, QualidadeArRepository repo) async {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: _overrides(repo),
      child: const QueimadaZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Qualidade do ar'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a aba mostra o índice, o nível e o que fazer agora', (
    tester,
  ) async {
    await _abrirAba(tester, _RepositorioFalso([Success(_qualidade(78))]));

    expect(find.text('Em construção (issue #17)'), findsNothing);
    expect(find.text('78'), findsOneWidget);
    expect(find.text('Aracaju'), findsOneWidget);
    expect(find.text('O que fazer agora'), findsOneWidget);
    for (final cuidado in NivelQualidadeAr.moderada.cuidados) {
      expect(find.text(cuidado), findsOneWidget);
    }
    expect(
      find.text('Partículas finas (MP2.5): 24,5 µg/m³', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('"Ver orientações de proteção" abre as dicas', (tester) async {
    await _abrirAba(tester, _RepositorioFalso([Success(_qualidade(130))]));

    // O botão fica abaixo da dobra, e a lista só monta o que aparece.
    await tester.scrollUntilVisible(
      find.text('Ver orientações de proteção'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Ver orientações de proteção'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Dicas respiratórias'), findsOneWidget);
  });

  testWidgets('sem dado nenhum, mostra o erro e tenta de novo', (tester) async {
    final repo = _RepositorioFalso([
      const Failed(NetworkFailure()),
      Success(_qualidade(42)),
    ]);
    await _abrirAba(tester, repo);

    // A Home já tentou uma vez; a aba usa o mesmo resultado.
    expect(find.text('Você está offline'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('42'), findsWidgets);
    expect(find.text('Boa'), findsWidgets);
  });

  testWidgets('o dado salvo no celular aparece com o horário dele', (
    tester,
  ) async {
    await _abrirAba(
      tester,
      _RepositorioFalso([Success(_qualidade(78, doCache: true))]),
    );

    expect(
      find.textContaining('Mostrando o dado das', skipOffstage: false),
      findsWidgets,
    );
  });

  test('o índice entra na prioridade dos focos (#23)', () async {
    final container = ProviderContainer(
      retry: semNovaTentativa,
      overrides: _overrides(_RepositorioFalso([Success(_qualidade(160))])),
    );
    addTearDown(container.dispose);

    final assinatura = container.listen<int?>(
      indiceQualidadeArProvider,
      (_, _) {},
    );
    addTearDown(assinatura.close);

    expect(container.read(indiceQualidadeArProvider), isNull);
    await container.read(qualidadeArAtualProvider.future);
    await container.pump();
    expect(container.read(indiceQualidadeArProvider), 160);
  });
}
