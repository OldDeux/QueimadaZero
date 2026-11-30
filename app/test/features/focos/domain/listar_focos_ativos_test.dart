import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/repositories/focos_repository.dart';
import 'package:queimada_zero/features/focos/domain/usecases/listar_focos_ativos.dart';

import '../fakes.dart';

class _Repositorio implements FocosRepository {
  _Repositorio(this.resultado);

  final Result<FocosAtivos> resultado;

  @override
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area) async =>
      resultado;
}

void main() {
  test('ordena os focos do mais recente ao mais antigo', () async {
    final listar = ListarFocosAtivos(
      _Repositorio(
        Success(
          FocosAtivos(
            focos: [
              focoDeTeste(
                id: 'antigo',
                latitude: -13.00561,
                idade: const Duration(hours: 5),
              ),
              focoDeTeste(id: 'novo', idade: const Duration(minutes: 10)),
            ],
            atualizadoEm: agoraDeTeste,
            doCache: true,
          ),
        ),
      ),
    );

    final focos = ((await listar(areaDeTeste)) as Success<FocosAtivos>).value;

    expect(focos.focos.map((f) => f.id), ['novo', 'antigo']);
    expect(focos.doCache, isTrue);
  });

  test('junta as detecções do mesmo fogo num foco só', () {
    final focos = ListarFocosAtivos.agrupar([
      focoDeTeste(id: 'goes-2', idade: const Duration(minutes: 10)),
      focoDeTeste(
        id: 'goes-1',
        idade: const Duration(minutes: 20),
        risco: NivelRisco.desconhecido,
      ),
      // A cerca de 1,1 km, ainda no mesmo fogo.
      focoDeTeste(
        id: 'noaa',
        latitude: -12.95233,
        idade: const Duration(minutes: 15),
        risco: NivelRisco.critico,
      ),
      // A cerca de 7 km: outro fogo.
      focoDeTeste(id: 'outro', latitude: -13.00561),
    ]);

    expect(focos, hasLength(2));
    final mesmoFogo = focos.firstWhere((f) => f.id == 'goes-1');
    expect(mesmoFogo.risco, NivelRisco.critico);
    expect(
      mesmoFogo.detectadoEm,
      agoraDeTeste.subtract(const Duration(minutes: 10)),
    );
    expect(focos.map((f) => f.id), contains('outro'));
  });

  test('repassa a falha do repositório', () async {
    final listar = ListarFocosAtivos(
      _Repositorio(const Failed(NetworkFailure())),
    );

    final resultado = await listar(areaDeTeste);

    expect((resultado as Failed).failure, isA<NetworkFailure>());
  });

  test('arredonda a posição para não buscar de novo a cada passo', () {
    final aqui = AreaBusca.emVoltaDe(-12.97111, -38.51083);
    final alguns100Metros = AreaBusca.emVoltaDe(-12.9705, -38.5122);

    expect(aqui, const AreaBusca(latitude: -12.95, longitude: -38.5));
    expect(alguns100Metros, aqui);
  });
}
