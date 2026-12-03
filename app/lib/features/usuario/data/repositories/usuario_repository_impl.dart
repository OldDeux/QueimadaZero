import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';
import '../datasources/usuario_local_datasource.dart';

/// Implementação do [UsuarioRepository] que converte exceções em falhas.
class UsuarioRepositoryImpl implements UsuarioRepository {
  const UsuarioRepositoryImpl(this._local);

  final UsuarioLocalDataSource _local;

  @override
  Future<Result<Usuario?>> buscar() => _tentar(() async {
    final nome = await _local.lerNome();
    // Um nome vazio conta como quem ainda não entrou.
    return nome == null || nome.trim().isEmpty ? null : Usuario(nome: nome);
  });

  @override
  Future<Result<void>> salvar(Usuario usuario) =>
      _tentar(() => _local.salvarNome(usuario.nome));

  @override
  Future<Result<void>> apagar() => _tentar(_local.apagarNome);

  Future<Result<T>> _tentar<T>(Future<T> Function() acao) async {
    try {
      return Success(await acao());
    } on CacheException catch (erro) {
      return Failed(CacheFailure(erro.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
