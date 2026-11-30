import '../../../../core/result.dart';
import '../entities/identificador_relato.dart';

/// Registro, no celular, dos relatos que já foram enviados.
abstract interface class EnviosRepository {
  Future<Result<bool>> jaEnviado(IdentificadorRelato id);

  /// Guarda que o relato [id] foi enviado agora.
  Future<Result<void>> registrarEnvio(IdentificadorRelato id);
}
