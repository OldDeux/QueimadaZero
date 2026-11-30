import '../../../focos/domain/entities/foco.dart';
import '../../domain/entities/alerta_proximidade.dart';

/// Conversão do [AlertaProximidade] para JSON, para salvar no celular.
abstract final class AlertaProximidadeModel {
  static Map<String, Object?> paraJson(AlertaProximidade alerta) => {
    'focoId': alerta.focoId,
    'distanciaKm': alerta.distanciaKm,
    'risco': alerta.risco.name,
    'recebidoEm': alerta.recebidoEm.toIso8601String(),
    'local': alerta.local,
    'visto': alerta.visto,
  };

  static AlertaProximidade deJson(Map<String, Object?> json) =>
      AlertaProximidade(
        focoId: json['focoId']! as String,
        distanciaKm: (json['distanciaKm']! as num).toDouble(),
        risco: NivelRisco.values.byName(json['risco']! as String),
        recebidoEm: DateTime.parse(json['recebidoEm']! as String),
        local: json['local'] as String?,
        visto: json['visto'] as bool? ?? false,
      );
}
