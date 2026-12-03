import 'package:crypto/crypto.dart';

import 'foto.dart';

/// Identifica uma ocorrência relatada, para não enviar a mesma duas vezes.
///
/// É o SHA-256 da foto já tratada ([Foto]). A mesma foto gera sempre o
/// mesmo identificador, então:
///
/// * tocar duas vezes em "Enviar" não cria dois relatos;
/// * reenviar um relato da fila (#29) depois de uma falha não o duplica.
///
/// A localização e o horário ficam de fora de propósito. O GPS muda alguns
/// metros entre uma tentativa e outra, e o horário muda a cada toque. Com
/// eles, o mesmo relato ganharia identificadores diferentes.
///
/// Relatos com fotos diferentes do mesmo fogo são ocorrências distintas. Quem
/// junta esses relatos é o agrupamento da issue #24.
final class IdentificadorRelato {
  const IdentificadorRelato(this.valor);

  factory IdentificadorRelato.daFoto(Foto foto) =>
      IdentificadorRelato(sha256.convert(foto.bytes).toString());

  /// 64 caracteres hexadecimais. Pode ser usado como id do documento no
  /// Firestore (#26), para o servidor também recusar a segunda gravação.
  final String valor;

  /// Protocolo curto para mostrar à pessoa, como "#QZ-2026-A1B2C3" (#81).
  ///
  /// Sai do próprio hash, então é o mesmo em qualquer tela e em qualquer
  /// celular, sem precisar de um número guardado no servidor.
  String protocolo(DateTime relatadoEm) =>
      '#QZ-${relatadoEm.year}-${valor.substring(0, 6).toUpperCase()}';

  @override
  bool operator ==(Object other) =>
      other is IdentificadorRelato && other.valor == valor;

  @override
  int get hashCode => valor.hashCode;

  @override
  String toString() => 'IdentificadorRelato($valor)';
}
