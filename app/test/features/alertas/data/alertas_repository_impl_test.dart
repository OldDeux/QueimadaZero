import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/alertas/data/models/alerta_proximidade_model.dart';
import 'package:queimada_zero/features/alertas/data/repositories/alertas_repository_impl.dart';
import 'package:queimada_zero/features/alertas/domain/entities/alerta_proximidade.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/prioridade_foco.dart';

import '../fakes.dart';

AlertaProximidade _alerta(String id, DateTime recebidoEm) => AlertaProximidade(
  focoId: id,
  distanciaKm: 3.2,
  risco: NivelRisco.alto,
  recebidoEm: recebidoEm,
);

void main() {
  test('lista do mais novo para o mais antigo e marca como visto', () async {
    final local = AlertasEmMemoria();
    final repository = AlertasRepositoryImpl(local);

    await repository.salvarAlertas([_alerta('a', DateTime(2026, 11, 29))]);
    await repository.salvarAlertas([_alerta('b', DateTime(2026, 11, 30))]);
    await repository.marcarComoVisto('a');

    final alertas =
        (await repository.listarAlertas() as Success<List<AlertaProximidade>>)
            .value;
    expect(alertas.map((a) => a.focoId), ['b', 'a']);
    expect(alertas.map((a) => a.visto), [false, true]);
  });

  test('o modelo volta igual depois de salvo em JSON', () {
    final original = AlertaProximidade(
      focoId: 'x',
      distanciaKm: 7.5,
      risco: NivelRisco.critico,
      recebidoEm: DateTime.utc(2026, 11, 30, 17, 26),
      local: 'Vila Nova',
      prioridade: NivelPrioridade.alta,
      visto: true,
    );

    final copia = AlertaProximidadeModel.deJson(
      AlertaProximidadeModel.paraJson(original),
    );

    expect(copia.focoId, 'x');
    expect(copia.distanciaKm, 7.5);
    expect(copia.risco, NivelRisco.critico);
    expect(copia.recebidoEm, original.recebidoEm);
    expect(copia.local, 'Vila Nova');
    expect(copia.prioridade, NivelPrioridade.alta);
    expect(copia.visto, isTrue);
  });

  test('alertas salvos antes da prioridade ficam sem prioridade', () {
    final json = AlertaProximidadeModel.paraJson(
      _alerta('antigo', DateTime.utc(2026, 11, 29)),
    )..remove('prioridade');

    expect(AlertaProximidadeModel.deJson(json).prioridade, isNull);
  });
}
