import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/theme/app_theme.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/entities/qualidade_ar.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/repositories/qualidade_ar_repository.dart';
import 'package:queimada_zero/features/qualidade_ar/presentation/pages/qualidade_ar_page.dart';
import 'package:queimada_zero/features/qualidade_ar/presentation/providers/qualidade_ar_providers.dart';
import 'package:queimada_zero/features/qualidade_ar/presentation/widgets/card_qualidade_ar.dart';
import 'package:queimada_zero/main.dart';

import '../../localizacao/fakes.dart';

final _medicao = DateTime.utc(2026, 11, 24, 17, 32);

/// Hora que o card mostra para a medição, no fuso do computador do teste.
String get _horaMedicao {
  final local = _medicao.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

final _moderada = QualidadeAr(indice: 78, pm25: 24.5, atualizadoEm: _medicao);

/// Repositório falso que devolve as respostas na ordem, uma por chamada.
class _RepositorioFalso implements QualidadeArRepository {
  _RepositorioFalso(this.respostas);

  final List<Future<Result<QualidadeAr>>> respostas;
  int chamadas = 0;
  Posicao? consultada;

  @override
  Future<Result<QualidadeAr>> buscarAtual(Posicao posicao) {
    consultada = posicao;
    return respostas[chamadas++];
  }
}

/// Abre o card. Com [gps], a localização está ligada (#20).
Future<void> _abrir(
  WidgetTester tester,
  QualidadeArRepository repo, {
  GpsFake? gps,
  Widget child = const CardQualidadeAr(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        qualidadeArRepositoryProvider.overrideWithValue(repo),
        gpsDataSourceProvider.overrideWithValue(gps ?? GpsFake()),
        preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
          PreferenciasFake(ativado: gps != null),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.claro,
        home: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  testWidgets('mostra o carregamento e depois o índice com o horário', (
    tester,
  ) async {
    final resposta = Completer<Result<QualidadeAr>>();
    await _abrir(tester, _RepositorioFalso([resposta.future]));

    expect(find.text('Carregando a qualidade do ar...'), findsOneWidget);

    resposta.complete(Success(_moderada));
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(find.text('Moderada'), findsOneWidget);
    expect(find.text('QUALIDADE DO AR · ARACAJU'), findsOneWidget);
    expect(
      find.text('Atualizado às $_horaMedicao · Fonte: Open-Meteo (CAMS)'),
      findsOneWidget,
    );
  });

  testWidgets('sem dado salvo, mostra o erro amigável e tenta de novo', (
    tester,
  ) async {
    final repo = _RepositorioFalso([
      Future.value(const Failed(NetworkFailure())),
      Future.value(Success(_moderada)),
    ]);
    await _abrir(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text('Você está offline'), findsOneWidget);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(repo.chamadas, 2);
  });

  testWidgets('se a atualização falha, mantém o dado salvo com o horário', (
    tester,
  ) async {
    final repo = _RepositorioFalso([
      Future.value(Success(_moderada)),
      Future.value(const Failed(NetworkFailure())),
    ]);
    await _abrir(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Atualizar qualidade do ar'));
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(
      find.text('Sem conexão. Mostrando o dado das $_horaMedicao.'),
      findsOneWidget,
    );
    expect(repo.chamadas, 2);
  });

  testWidgets('com a localização ligada, usa a posição do GPS', (tester) async {
    final gps = GpsFake();
    final repo = _RepositorioFalso([
      Future.value(Success(_moderada)),
      Future.value(Success(_moderada)),
    ]);
    await _abrir(tester, repo, gps: gps);
    await tester.pumpAndSettle();
    gps.controlador.add(posicaoDeTeste);
    await tester.pumpAndSettle();

    expect(find.text('QUALIDADE DO AR · PERTO DE VOCÊ'), findsOneWidget);
    expect(repo.consultada!.latitude, posicaoDeTeste.latitude);
    expect(repo.consultada!.longitude, posicaoDeTeste.longitude);
  });

  testWidgets('sem localização, consulta Aracaju', (tester) async {
    final repo = _RepositorioFalso([Future.value(Success(_moderada))]);
    await _abrir(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text('QUALIDADE DO AR · ARACAJU'), findsOneWidget);
    expect(repo.consultada!.latitude, posicaoAracaju.latitude);
  });

  testWidgets('o dado salvo no celular aparece com o horário dele', (
    tester,
  ) async {
    final salvo = QualidadeAr(
      indice: 78,
      pm25: 24.5,
      atualizadoEm: _medicao,
      doCache: true,
    );
    await _abrir(tester, _RepositorioFalso([Future.value(Success(salvo))]));
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(
      find.text('Não deu para atualizar. Mostrando o dado das $_horaMedicao.'),
      findsOneWidget,
    );
  });

  testWidgets('a aba mostra AQI, MP2.5 e atualiza em cinco minutos', (
    tester,
  ) async {
    final outraMedicao = QualidadeAr(
      indice: 102,
      pm25: 31.2,
      atualizadoEm: DateTime.utc(2026, 11, 24, 17, 37),
    );
    final repo = _RepositorioFalso([
      Future.value(Success(_moderada)),
      Future.value(Success(outraMedicao)),
    ]);
    await _abrir(tester, repo, child: const QualidadeArPage());
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(find.text('24.5 µg/m³'), findsOneWidget);
    expect(find.text('Sobre o índice'), findsOneWidget);
    expect(find.text('Em construção'), findsNothing);

    await tester.pump(intervaloAtualizacaoQualidadeAr);
    await tester.pumpAndSettle();

    expect(repo.chamadas, 2);
    expect(find.text('31.2 µg/m³'), findsOneWidget);
    expect(find.text('Ruim'), findsOneWidget);
  });

  test('a prioridade recebe o AQI atual', () async {
    final container = ProviderContainer(
      overrides: [
        qualidadeArAtualProvider.overrideWith((ref) async => _moderada),
      ],
    );
    addTearDown(container.dispose);

    await container.read(qualidadeArAtualProvider.future);

    expect(container.read(indiceQualidadeArProvider), 78);
  });
}
