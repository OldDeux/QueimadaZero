import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/usuario_repository.dart';

/// Sai do app: apaga o nome, e a tela de entrada aparece de novo.
class Sair implements UseCase<void, NoParams> {
  const Sair(this._repository);

  final UsuarioRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) => _repository.apagar();
}
