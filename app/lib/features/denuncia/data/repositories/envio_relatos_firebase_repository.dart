import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/repositories/fila_relatos_repository.dart';
import '../datasources/denuncia_remote_datasource.dart';

/// Envio anônimo do relato ao Firebase (#26). É o envio que a fila (#29)
/// usa.
class EnvioRelatosFirebaseRepository implements EnvioRelatosRepository {
  const EnvioRelatosFirebaseRepository(this._remoto);

  final DenunciaRemoteDataSource _remoto;

  @override
  Future<Result<void>> enviar(RelatoPendente relato) async {
    try {
      await _remoto.enviar(relato);
      return const Success(null);
    } on NetworkException catch (e) {
      return Failed(NetworkFailure(e.message));
    } on ServerException catch (e) {
      // As regras recusam o segundo envio do mesmo relato. Se ele já está
      // lá (o app fechou antes de registrar o envio, por exemplo), deu certo.
      if (e.statusCode == 403 && await _jaRecebido(relato.id)) {
        return const Success(null);
      }
      return Failed(ServerFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }

  Future<bool> _jaRecebido(IdentificadorRelato id) async {
    try {
      return await _remoto.jaRecebida(id);
    } catch (_) {
      return false;
    }
  }
}
