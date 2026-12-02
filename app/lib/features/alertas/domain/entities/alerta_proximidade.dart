import '../../../focos/domain/entities/foco.dart';
import '../../../focos/domain/entities/prioridade_foco.dart';

/// Alerta de um foco de queimada perto da pessoa.
final class AlertaProximidade {
  const AlertaProximidade({
    required this.focoId,
    required this.distanciaKm,
    required this.risco,
    required this.recebidoEm,
    this.local,
    this.prioridade,
    this.visto = false,
  });

  /// Cada foco gera no máximo um alerta, para não repetir o mesmo evento.
  final String focoId;

  /// Distância da pessoa até o foco no momento do alerta.
  final double distanciaKm;
  final NivelRisco risco;
  final DateTime recebidoEm;
  final String? local;

  /// Prioridade do foco no momento do alerta (#23). Fica `null` nos
  /// alertas salvos antes da classificação existir.
  final NivelPrioridade? prioridade;
  final bool visto;

  AlertaProximidade copyWith({bool? visto}) => AlertaProximidade(
    focoId: focoId,
    distanciaKm: distanciaKm,
    risco: risco,
    recebidoEm: recebidoEm,
    local: local,
    prioridade: prioridade,
    visto: visto ?? this.visto,
  );
}
