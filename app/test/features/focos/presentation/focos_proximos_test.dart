import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/app.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/alertas/presentation/providers/alertas_providers.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/repositories/focos_repository.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/main.dart';

import '../../alertas/fakes.dart';
import '../../localizacao/fakes.dart';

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

late GpsFake _gps;

Future<void> _abrirApp(
  WidgetTester tester,
  _Repositorio repositorio, {
  bool localizacao = true,
}) async {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        gpsDataSourceProvider.overrideWithValue(_gps),
        preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
          PreferenciasFake(ativado: localizacao),
        ),
        alertasLocalDataSourceProvider.overrideWithValue(AlertasEmMemoria()),
        focosRepositoryProvider.overrideWithValue(repositorio),
      ],
      child: const QueimadaZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
  _gps.controlador.add(posicaoDeTeste);
  await tester.pumpAndSettle();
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

    expect(find.text('Alta'), findsOne);
    expect(find.text('Baixa'), findsOne);
    expect(
      tester.getTopLeft(find.text('Lauro de Freitas, BA')).dy,
      lessThan(tester.getTopLeft(find.text('Município não informado')).dy),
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
}
