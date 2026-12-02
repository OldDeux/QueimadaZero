import '../../../../core/result.dart';
import '../entities/usuario.dart';

/// Contrato do nome guardado no celular.
abstract interface class UsuarioRepository {
  /// O usuário salvo, ou `null` se a pessoa ainda não entrou.
  Future<Result<Usuario?>> buscar();

  Future<Result<void>> salvar(Usuario usuario);

  /// Apaga o nome. Os relatos e as configurações continuam no celular.
  Future<Result<void>> apagar();
}
