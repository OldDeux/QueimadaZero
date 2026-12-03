import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/usuario.dart';
import '../repositories/usuario_repository.dart';

/// Lê o usuário salvo no celular, ou `null` se ninguém entrou ainda.
class BuscarUsuario implements UseCase<Usuario?, NoParams> {
  const BuscarUsuario(this._repository);

  final UsuarioRepository _repository;

  @override
  Future<Result<Usuario?>> call(NoParams params) => _repository.buscar();
}
