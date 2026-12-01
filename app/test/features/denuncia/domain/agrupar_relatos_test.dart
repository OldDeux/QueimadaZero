import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/relatos_repository.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/agrupar_relatos.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';

final _agora = DateTime(2026, 12, 1, 15);

/// Relato perto do Parque da Cidade, em Salvador, [minutos] atrás.
RelatoFumaca _relato(
  String id, {
  double latitude = -12.9500,
  double longitude = -38.5050,
  int minutos = 30,
}) => RelatoFumaca(
  id: id,
  latitude: latitude,
  longitude: longitude,
  enviadoEm: _agora.subtract(Duration(minutes: minutos)),
);

/// Foco do INPE a cerca de 1 km dos relatos.
final _foco = Foco(
  id: 'parque',
  latitude: -12.94233,
  longitude: -38.51083,
  risco: NivelRisco.alto,
  detectadoEm: _agora,
);

class _Repositorio implements RelatosRepository {
  _Repositorio(this.resultado);

  final Result<List<RelatoFumaca>> resultado;

  @override
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area) async =>
      resultado;
}

void main() {
  group('agrupar', () {
    test('relatos perto e na mesma hora viram um grupo só', () {
      final agrupados = AgruparRelatos.agrupar([
        _relato('a', minutos: 50),
        _relato('b', latitude: -12.9460, longitude: -38.5130, minutos: 35),
        _relato('c', latitude: -12.9540, longitude: -38.5000, minutos: 10),
      ], []);

      expect(agrupados.grupos, hasLength(1));
      expect(agrupados.grupos.single.quantidade, 3);
      expect(agrupados.grupos.single.relatos.map((r) => r.id), ['a', 'b', 'c']);
    });

    test('relatos a mais de 3 km ficam em grupos diferentes', () {
      final agrupados = AgruparRelatos.agrupar([
        _relato('salvador'),
        _relato('lauro', latitude: -12.8900, longitude: -38.3300),
      ], []);

      expect(agrupados.grupos, hasLength(2));
    });

    test('o mesmo lugar 7 horas depois é outra ocorrência', () {
      final agrupados = AgruparRelatos.agrupar([
        _relato('manha', minutos: 8 * 60),
        _relato('tarde', minutos: 60),
      ], []);

      expect(agrupados.grupos, hasLength(2));
    });

    test('o grupo é ligado ao foco do INPE a até 5 km', () {
      final agrupados = AgruparRelatos.agrupar(
        [_relato('a'), _relato('b')],
        [_foco],
      );

      expect(agrupados.grupos.single.focoId, 'parque');
      expect(agrupados.relatosPorFoco, {'parque': 2});
      expect(agrupados.semFoco, isEmpty);
    });

    test('sem foco a até 5 km, o grupo fica como fumaça relatada', () {
      final agrupados = AgruparRelatos.agrupar(
        [_relato('longe', latitude: -12.9000, longitude: -38.4000)],
        [_foco],
      );

      expect(agrupados.grupos.single.focoId, isNull);
      expect(agrupados.relatosPorFoco, isEmpty);
      expect(agrupados.semFoco, hasLength(1));
    });

    test('dois grupos do mesmo foco somam os relatos', () {
      final agrupados = AgruparRelatos.agrupar(
        [
          _relato('manha', minutos: 8 * 60),
          _relato('tarde-1', minutos: 60),
          _relato('tarde-2', minutos: 30),
        ],
        [_foco],
      );

      expect(agrupados.grupos, hasLength(2));
      expect(agrupados.relatosPorFoco, {'parque': 3});
    });
  });

  group('AgruparRelatos', () {
    const area = AreaBusca(latitude: -12.95, longitude: -38.5);

    test('deixa de fora os relatos de mais de 24 horas', () async {
      final caso = AgruparRelatos(
        _Repositorio(
          Success([_relato('ontem', minutos: 25 * 60), _relato('hoje')]),
        ),
        agora: () => _agora,
      );

      final resultado = await caso(
        AgruparRelatosParams(area: area, focos: [_foco]),
      );

      final agrupados = (resultado as Success<RelatosAgrupados>).value;
      expect(agrupados.grupos.single.relatos.single.id, 'hoje');
    });

    test('repassa a falha da fonte de relatos', () async {
      final caso = AgruparRelatos(
        _Repositorio(const Failed(NetworkFailure())),
        agora: () => _agora,
      );

      final resultado = await caso(
        const AgruparRelatosParams(area: area, focos: []),
      );

      expect((resultado as Failed).failure, isA<NetworkFailure>());
    });
  });
}
