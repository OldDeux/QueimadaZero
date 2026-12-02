import '../../../focos/domain/entities/foco.dart';
import '../../../focos/domain/entities/prioridade_foco.dart';
import '../../domain/entities/alerta_proximidade.dart';

/// Conversão do [AlertaProximidade] para JSON, para salvar no celular.
abstract final class AlertaProximidadeModel {
  static Map<String, Object?> paraJson(AlertaProximidade alerta) => {
    'focoId': alerta.focoId,
    'distanciaKm': alerta.distanciaKm,
    'risco': alerta.risco.name,
    'recebidoEm': alerta.recebidoEm.toIso8601String(),
    'local': alerta.local,
    'prioridade': alerta.prioridade?.name,
    'visto': alerta.visto,
    'fumacaEstimada': alerta.fumacaEstimada,
  };

  static AlertaProximidade deJson(Map<String, Object?> json) =>
      AlertaProximidade(
        focoId: json['focoId']! as String,
        distanciaKm: (json['distanciaKm']! as num).toDouble(),
        risco: NivelRisco.values.byName(json['risco']! as String),
        recebidoEm: DateTime.parse(json['recebidoEm']! as String),
        local: json['local'] as String?,
        prioridade: NivelPrioridade.values.asNameMap()[json['prioridade']],
        visto: json['visto'] as bool? ?? false,
        fumacaEstimada: json['fumacaEstimada'] as bool? ?? false,
      );
}
