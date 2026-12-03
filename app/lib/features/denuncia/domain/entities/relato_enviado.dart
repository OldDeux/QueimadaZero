import 'identificador_relato.dart';

/// Registro local de um envio, sem guardar outra cópia da foto ou do GPS.
final class RelatoEnviado {
  const RelatoEnviado({required this.id, required this.enviadoEm});

  final IdentificadorRelato id;
  final DateTime enviadoEm;
}
