import 'package:flutter/material.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/app.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/alertas/domain/entities/alerta_proximidade.dart';
import 'package:queimada_zero/features/alertas/presentation/providers/alertas_providers.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/relatos_repository.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/relatos_providers.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/entities/vento.dart';
import 'package:queimada_zero/features/focos/domain/repositories/focos_repository.dart';
import 'package:queimada_zero/features/focos/presentation/pages/mapa_page.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';
import 'package:queimada_zero/features/focos/presentation/widgets/focos_mapa.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/main.dart';

import '../../../helpers/qualidade_ar_falsa.dart';
import '../../alertas/fakes.dart';
import '../../localizacao/fakes.dart';
import '../../usuario/fakes.dart';
import '../mapa_falso.dart';

/// Repositório que devolve [resultado] e conta as consultas.
class _Repositorio implements FocosRepository {
  _Repositorio(this.resultado);

  Result<FocosAtivos> resultado;
  int consultas = 0;

  @override
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area) async {
    consultas++;
    return resultado;
  }
}

/// Relatos de fumaça de outras pessoas (#24).
class _Relatos implements RelatosRepository {
  _Relatos(this.relatos);

  final List<RelatoFumaca> relatos;

  @override
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area) async =>
      Success(relatos);
}

late GpsFake _gps;

Future<void> _abrirApp(
  WidgetTester tester,
  _Repositorio repositorio, {
  bool localizacao = true,
  VisualizacaoFocos visualizacao = VisualizacaoFocos.lista,
  List<RelatoFumaca>? relatos,
  DateTime? agora,
  List<String> alertasDados = const [],
}) async {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        usuarioQueEntrou(),
        gpsDataSourceProvider.overrideWithValue(_gps),
        preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
          PreferenciasFake(ativado: localizacao),
        ),
        alertasLocalDataSourceProvider.overrideWithValue(
          AlertasEmMemoria()
            ..alertas = [
              for (final id in alertasDados)
                AlertaProximidade(
                  focoId: id,
                  distanciaKm: 5,
                  risco: NivelRisco.alto,
                  recebidoEm: DateTime(2026, 11, 30),
                  visto: true,
                ),
            ],
        ),
        focosRepositoryProvider.overrideWithValue(repositorio),
        tileProviderProvider.overrideWithValue(TileProviderFalso()),
        qualidadeArFalsa,
        if (relatos != null)
          relatosRepositoryProvider.overrideWithValue(_Relatos(relatos)),
        if (agora != null) agoraProvider.overrideWithValue(() => agora),
      ],
      child: const QueimadaZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
  _gps.controlador.add(posicaoDeTeste);
  await tester.pumpAndSettle();
  if (visualizacao == VisualizacaoFocos.lista) {
    await tester.tap(find.text('Lista'));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() => _gps = GpsFake());

  testWidgets('lista os focos perto com a fonte e a distância', (tester) async {
    // O foco a 25 km aparece na lista, mas fica fora do raio do alerta.
    final repositorio = _Repositorio(
      Success(FocosAtivos(focos: [focoLonge], atualizadoEm: DateTime.now())),
    );
    await _abrirApp(tester, repositorio);

    expect(find.text('Focos perto de você'), findsOne);
    expect(find.textContaining('Fonte: INPE · atualizado hoje'), findsOne);
    expect(find.textContaining('25,0 km · risco alto'), findsOne);
    expect(find.text('Alerta de proximidade'), findsNothing);
  });

  testWidgets('avisa quando não há focos perto', (tester) async {
    await _abrirApp(
      tester,
      _Repositorio(
        Success(FocosAtivos(focos: const [], atualizadoEm: DateTime.now())),
      ),
    );

    expect(
      find.text(
        'Nenhum foco de queimada num raio de 30 km nas últimas 24 horas.',
      ),
      findsOne,
    );
  });

  testWidgets('põe o foco mais importante primeiro, com o selo', (
    tester,
  ) async {
    // A 12 km, fora do raio do alerta, mas numa área urbana.
    final cidade = Foco(
      id: 'cidade',
      latitude: -13.07911,
      longitude: longitudeBase,
      risco: NivelRisco.moderado,
      detectadoEm: DateTime.now(),
      local: 'Lauro de Freitas, BA',
      ocupacao: OcupacaoSolo.urbana,
    );
    await _abrirApp(
      tester,
      _Repositorio(
        Success(
          FocosAtivos(focos: [focoLonge, cidade], atualizadoEm: DateTime.now()),
        ),
      ),
    );

    // Com o card de qualidade do ar no topo, o segundo foco pode ficar
    // abaixo da dobra.
    expect(find.text('Alta'), findsOne);
    expect(find.text('Baixa', skipOffstage: false), findsOne);
    expect(
      tester.getTopLeft(find.text('Lauro de Freitas, BA')).dy,
      lessThan(
        tester
            .getTopLeft(
              find.text('Município não informado', skipOffstage: false),
            )
            .dy,
      ),
    );
  });

  testWidgets('avisa quando os focos são os salvos', (tester) async {
    await _abrirApp(
      tester,
      _Repositorio(
        Success(
          FocosAtivos(
            focos: [focoLonge],
            atualizadoEm: DateTime.now(),
            doCache: true,
          ),
        ),
      ),
    );

    expect(
      find.textContaining('Não foi possível atualizar. Mostrando os focos'),
      findsOne,
    );
    expect(find.textContaining('25,0 km'), findsOne);
  });

  testWidgets('sem dados novos, mostra a fumaça estimada pelo vento', (
    tester,
  ) async {
    // Foco 25 km ao sul; vento sul de 10 km/h há 2 horas: a fumaça chegou a
    // 5 km da pessoa (#25). O alerta desse foco já foi dado.
    final salvoEm = DateTime(2026, 11, 30, 12);
    await _abrirApp(
      tester,
      _Repositorio(
        Success(
          FocosAtivos(
            focos: [focoLonge],
            atualizadoEm: salvoEm,
            doCache: true,
            vento: const Vento(velocidadeKmh: 10, direcaoGraus: 180),
          ),
        ),
      ),
      agora: salvoEm.add(const Duration(hours: 2)),
      alertasDados: [focoLonge.id],
    );

    expect(
      find.textContaining(
        'fumaça foi estimada pelo vento de 10 km/h vindo do sul',
      ),
      findsOne,
    );
    // Com o card de qualidade do ar no topo, o foco pode ficar abaixo da
    // dobra.
    expect(
      find.textContaining('fumaça estimada a 5,0 km', skipOffstage: false),
      findsOne,
    );
  });

  testWidgets('sem rede e sem cache, mostra o erro e tenta de novo', (
    tester,
  ) async {
    final repositorio = _Repositorio(const Failed(NetworkFailure()));
    await _abrirApp(tester, repositorio);

    expect(find.text('Você está offline'), findsOne);
    final antes = repositorio.consultas;

    repositorio.resultado = Success(
      FocosAtivos(focos: const [], atualizadoEm: DateTime.now()),
    );
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(repositorio.consultas, antes + 1);
    expect(find.text('Focos perto de você'), findsOne);
  });

  testWidgets('sem localização, pede para ativar e não consulta o INPE', (
    tester,
  ) async {
    final repositorio = _Repositorio(
      Success(FocosAtivos(focos: const [], atualizadoEm: DateTime.now())),
    );
    await _abrirApp(tester, repositorio, localizacao: false);

    expect(
      find.text('Ative a localização para ver os focos perto de você.'),
      findsOne,
    );
    expect(repositorio.consultas, 0);
  });

  group('mapa (#11)', () {
    // A 12 km, fora do raio do alerta, numa área urbana: prioridade alta.
    final cidade = Foco(
      id: 'cidade',
      latitude: -13.07911,
      longitude: longitudeBase,
      risco: NivelRisco.moderado,
      detectadoEm: DateTime.now(),
      local: 'Lauro de Freitas, BA',
      ocupacao: OcupacaoSolo.urbana,
    );

    testWidgets('abre no mapa, com prioridade nos marcadores e o crédito', (
      tester,
    ) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(
            FocosAtivos(
              focos: [focoLonge, cidade],
              atualizadoEm: DateTime.now(),
            ),
          ),
        ),
        visualizacao: VisualizacaoFocos.mapa,
      );

      expect(find.byType(FocosMapa), findsOne);
      expect(find.textContaining('Fonte: INPE'), findsOne);
      expect(find.text('© OpenStreetMap contributors'), findsOne);
      expect(
        find.bySemanticsLabel('Foco em Lauro de Freitas, BA, prioridade alta'),
        findsOne,
      );
    });

    testWidgets('alterna marcadores e calor com legenda de 24 horas', (
      tester,
    ) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(FocosAtivos(focos: [cidade], atualizadoEm: DateTime.now())),
        ),
        visualizacao: VisualizacaoFocos.mapa,
      );
      expect(find.byType(MarkerClusterLayerWidget), findsOne);
      expect(find.byType(HeatMapLayer), findsNothing);

      await tester.tap(find.text('Calor'));
      await tester.pumpAndSettle();

      expect(find.byType(MarkerClusterLayerWidget), findsNothing);
      expect(find.byType(HeatMapLayer), findsOne);
      expect(find.text('Intensidade · últimas 24 horas'), findsOne);
      expect(find.text('Crítico'), findsOne);

      await tester.tap(find.text('Focos'));
      await tester.pumpAndSettle();
      expect(find.byType(MarkerClusterLayerWidget), findsOne);
      expect(find.byType(HeatMapLayer), findsNothing);
    });

    testWidgets('tocar no foco mostra os detalhes com a prioridade', (
      tester,
    ) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(FocosAtivos(focos: [cidade], atualizadoEm: DateTime.now())),
        ),
        visualizacao: VisualizacaoFocos.mapa,
      );

      await tester.tap(
        find.bySemanticsLabel('Foco em Lauro de Freitas, BA, prioridade alta'),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('12,0 km · risco moderado'), findsOne);
      expect(find.text('Alta'), findsOne);
    });

    testWidgets('mostra os focos salvos também no mapa', (tester) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(
            FocosAtivos(
              focos: [cidade],
              atualizadoEm: DateTime.now(),
              doCache: true,
            ),
          ),
        ),
        visualizacao: VisualizacaoFocos.mapa,
      );

      expect(find.textContaining('Mostrando os focos salvos'), findsOne);
    });

    testWidgets('troca entre o mapa e a lista', (tester) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(FocosAtivos(focos: [cidade], atualizadoEm: DateTime.now())),
        ),
        visualizacao: VisualizacaoFocos.mapa,
      );

      await tester.tap(find.text('Lista'));
      await tester.pumpAndSettle();
      expect(find.text('Focos perto de você'), findsOne);
      expect(find.byType(FocosMapa), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedButton<VisualizacaoFocos>),
          matching: find.text('Mapa'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FocosMapa), findsOne);
    });
  });

  group('relatos agrupados (#24)', () {
    RelatoFumaca relato(String id, double latitude, double longitude) =>
        RelatoFumaca(
          id: id,
          latitude: latitude,
          longitude: longitude,
          enviadoEm: DateTime.now().subtract(const Duration(minutes: 20)),
        );

    testWidgets('mostra os relatos no foco e a fumaça sem foco', (
      tester,
    ) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(
            FocosAtivos(focos: [focoLonge], atualizadoEm: DateTime.now()),
          ),
        ),
        relatos: [
          // Perto do foco a 25 km.
          relato('a', -13.1900, longitudeBase),
          relato('b', -13.2000, longitudeBase),
          relato('c', -13.1950, -38.5050),
          // A 12 km ao norte, sem foco perto.
          relato('d', -12.8630, longitudeBase),
          relato('e', -12.8640, longitudeBase),
        ],
      );

      expect(find.textContaining('3 relatos de fumaça'), findsOne);
      await tester.scrollUntilVisible(find.text('2 relatos de fumaça'), 200);
      expect(find.text('Fumaça relatada sem foco do satélite'), findsOne);
      expect(find.text('2 relatos de fumaça'), findsOne);
    });

    testWidgets('sem fonte de relatos, nada muda na lista', (tester) async {
      await _abrirApp(
        tester,
        _Repositorio(
          Success(
            FocosAtivos(focos: [focoLonge], atualizadoEm: DateTime.now()),
          ),
        ),
      );

      expect(
        find.textContaining(RegExp(r'\d+ relatos? de fumaça')),
        findsNothing,
      );
      expect(find.text('Fumaça relatada sem foco do satélite'), findsNothing);
    });
  });
}
