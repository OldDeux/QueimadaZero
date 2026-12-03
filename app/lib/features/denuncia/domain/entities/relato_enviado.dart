import 'identificador_relato.dart';

/// Registro local de um envio. Não guarda outra cópia da foto.
final class RelatoEnviado {
  const RelatoEnviado({
    required this.id,
    required this.enviadoEm,
    this.detalhes,
  });

  final IdentificadorRelato id;
  final DateTime enviadoEm;

  /// Posição, hora e descrição guardadas no envio (#82). Fica `null` nos
  /// relatos enviados antes desta versão do app.
  final DetalhesRelato? detalhes;

  /// Hora em que a pessoa relatou. Sem os detalhes, usa a hora do envio.
  DateTime get relatadoEm => detalhes?.relatadoEm ?? enviadoEm;

  /// O mesmo protocolo da tela de relato enviado (#81).
  String get protocolo => id.protocolo(relatadoEm);
}

/// O que o celular guarda de um relato enviado, para mostrar o status (#82)
/// e os detalhes (#83).
final class DetalhesRelato {
  const DetalhesRelato({
    required this.latitude,
    required this.longitude,
    required this.relatadoEm,
    this.descricao,
    this.confirmadoEm,
  });

  final double latitude;
  final double longitude;
  final DateTime relatadoEm;
  final String? descricao;

  /// Quando o app viu o relato confirmado. Fica guardado porque, depois de
  /// 24 horas, o relato sai do agrupamento (#24) e não daria mais para ver.
  final DateTime? confirmadoEm;

  DetalhesRelato confirmado(DateTime em) => DetalhesRelato(
    latitude: latitude,
    longitude: longitude,
    relatadoEm: relatadoEm,
    descricao: descricao,
    confirmadoEm: confirmadoEm ?? em,
  );
}
