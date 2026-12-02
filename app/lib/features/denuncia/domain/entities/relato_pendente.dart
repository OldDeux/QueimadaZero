import 'foto.dart';
import 'identificador_relato.dart';

/// Relato completo guardado no celular até ser enviado (#29).
final class RelatoPendente {
  const RelatoPendente({
    required this.id,
    required this.foto,
    required this.latitude,
    required this.longitude,
    required this.criadoEm,
    this.descricao,
    this.tentativas = 0,
  });

  /// O mesmo id do documento no Firestore (#26), para o reenvio não
  /// duplicar o relato (#28).
  final IdentificadorRelato id;

  /// Foto já tratada, sem EXIF (#27).
  final Foto foto;
  final double latitude;
  final double longitude;

  /// Hora em que a pessoa tocou em "Enviar", e não a do envio de fato.
  final DateTime criadoEm;
  final String? descricao;

  /// Quantas vezes o envio já falhou.
  final int tentativas;

  RelatoPendente comMaisUmaTentativa() => RelatoPendente(
    id: id,
    foto: foto,
    latitude: latitude,
    longitude: longitude,
    criadoEm: criadoEm,
    descricao: descricao,
    tentativas: tentativas + 1,
  );
}
