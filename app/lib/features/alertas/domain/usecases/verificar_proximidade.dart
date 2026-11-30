import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../focos/domain/entities/foco.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../../../../core/geo/distancia.dart';
import '../entities/alerta_proximidade.dart';
import '../repositories/alertas_repository.dart';

final class VerificarProximidadeParams {
  const VerificarProximidadeParams({
    required this.posicao,
    required this.focos,
    this.raioKm = VerificarProximidade.raioPadraoKm,
  });

  final Posicao posicao;
  final List<Foco> focos;
  final double raioKm;
}

/// Gera os alertas dos focos que estão perto da pessoa.
///
/// Roda a cada nova posição e a cada nova lista de focos. Um foco que já
/// gerou alerta não gera outro, nem depois de fechar e abrir o app.
/// Devolve só os alertas novos, do foco mais perto para o mais longe.
class VerificarProximidade
    implements UseCase<List<AlertaProximidade>, VerificarProximidadeParams> {
  const VerificarProximidade(this._repository, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  /// Distância máxima para alertar. A fumaça de um foco a 10 km já pode
  /// chegar até a pessoa, dependendo do vento.
  static const raioPadraoKm = 10.0;

  final AlertasRepository _repository;
  final DateTime Function() _agora;

  @override
  Future<Result<List<AlertaProximidade>>> call(
    VerificarProximidadeParams params,
  ) async {
    final List<AlertaProximidade> historico;
    switch (await _repository.listarAlertas()) {
      case Success(:final value):
        historico = value;
      case Failed(:final failure):
        return Failed(failure);
    }
    final jaAlertados = {for (final alerta in historico) alerta.focoId};

    final agora = _agora();
    final novos = <AlertaProximidade>[];
    for (final foco in params.focos) {
      if (jaAlertados.contains(foco.id)) continue;
      final distancia = distanciaEmKm(
        params.posicao.latitude,
        params.posicao.longitude,
        foco.latitude,
        foco.longitude,
      );
      if (distancia > params.raioKm) continue;
      novos.add(
        AlertaProximidade(
          focoId: foco.id,
          distanciaKm: distancia,
          risco: foco.risco,
          recebidoEm: agora,
          local: foco.local,
        ),
      );
    }
    if (novos.isEmpty) return const Success([]);

    novos.sort((a, b) => a.distanciaKm.compareTo(b.distanciaKm));
    final salvo = await _repository.salvarAlertas(novos);
    if (salvo case Failed(:final failure)) return Failed(failure);
    return Success(novos);
  }
}
