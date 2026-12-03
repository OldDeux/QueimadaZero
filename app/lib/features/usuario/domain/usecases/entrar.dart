import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/usuario.dart';
import '../repositories/usuario_repository.dart';

/// Entra no app com o nome digitado: confere o nome e salva no celular.
class Entrar implements UseCase<Usuario, String> {
  const Entrar(this._repository);

  final UsuarioRepository _repository;

  @override
  Future<Result<Usuario>> call(String nome) async {
    final erro = Usuario.validarNome(nome);
    if (erro != null) return Failed(NomeInvalidoFailure(erro));

    final usuario = Usuario(nome: Usuario.limparNome(nome));
    final resultado = await _repository.salvar(usuario);
    return resultado.fold(Failed.new, (_) => Success(usuario));
  }
}
