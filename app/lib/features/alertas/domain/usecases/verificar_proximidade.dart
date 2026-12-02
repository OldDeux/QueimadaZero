import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../focos/domain/entities/foco.dart';
import '../../../focos/domain/usecases/classificar_prioridade.dart';
import '../../../focos/domain/usecases/estimar_fumaca.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../../../../core/geo/distancia.dart';
import '../entities/alerta_proximidade.dart';
import '../repositories/alertas_repository.dart';

final class VerificarProximidadeParams {
  const VerificarProximidadeParams({
    required this.posicao,
    required this.focos,
    this.raioKm = VerificarProximidade.raioPadraoKm,
    this.contexto = _semDadosExtras,
    this.fumaca = const {},
  });

  final Posicao posicao;
  final List<Foco> focos;
  final double raioKm;

  /// Monta o contexto da prioridade de cada foco. Por padrão, só com a
  /// distância.
  final ContextoPrioridade Function(Foco foco, double distanciaKm) contexto;

  /// Fumaça estimada pelo vento, pelo id do foco (#25). Quando o foco tem
  /// estimativa, a distância é até a área de fumaça.
  final Map<String, FumacaEstimada> fumaca;

  static ContextoPrioridade _semDadosExtras(Foco _, double distanciaKm) =>
      ContextoPrioridade(distanciaKm: distanciaKm);
}

/// Gera os alertas dos focos que estão perto da pessoa.
///
/// Roda a cada nova posição e a cada nova lista de focos. Um foco que já
/// gerou alerta não gera outro, nem depois de fechar e abrir o app.
/// Devolve só os alertas novos, do mais importante para o menos importante
/// (#23) e, no empate, do mais perto para o mais longe.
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
    final pontuacoes = <String, double>{};
    for (final foco in params.focos) {
      if (jaAlertados.contains(foco.id)) continue;
      final estimada = params.fumaca[foco.id];
      final distancia =
          estimada?.distanciaAte(
            params.posicao.latitude,
            params.posicao.longitude,
          ) ??
          distanciaEmKm(
            params.posicao.latitude,
            params.posicao.longitude,
            foco.latitude,
            foco.longitude,
          );
      if (distancia > params.raioKm) continue;
      final prioridade = ClassificarPrioridade.classificar(
        foco,
        params.contexto(foco, distancia),
      );
      pontuacoes[foco.id] = prioridade.pontuacao;
      novos.add(
        AlertaProximidade(
          focoId: foco.id,
          distanciaKm: distancia,
          risco: foco.risco,
          recebidoEm: agora,
          local: foco.local,
          prioridade: prioridade.nivel,
          fumacaEstimada: estimada != null,
        ),
      );
    }
    if (novos.isEmpty) return const Success([]);

    novos.sort((a, b) {
      final porPrioridade = pontuacoes[b.focoId]!.compareTo(
        pontuacoes[a.focoId]!,
      );
      return porPrioridade != 0
          ? porPrioridade
          : a.distanciaKm.compareTo(b.distanciaKm);
    });
    final salvo = await _repository.salvarAlertas(novos);
    if (salvo case Failed(:final failure)) return Failed(failure);
    return Success(novos);
  }
}
