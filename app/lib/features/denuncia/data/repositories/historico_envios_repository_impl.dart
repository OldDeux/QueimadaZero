import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_enviado.dart';
import '../../domain/repositories/historico_envios_repository.dart';
import '../datasources/envios_local_datasource.dart';

/// Lê o mesmo registro de envios da issue #28, sem alterar seus dados.
class HistoricoEnviosRepositoryImpl implements HistoricoEnviosRepository {
  const HistoricoEnviosRepositoryImpl(this._local);

  final EnviosLocalDataSource _local;

  @override
  Future<Result<List<RelatoEnviado>>> listar() async {
    try {
      final registros = await _local.lerEnvios();
      final relatos = [
        for (final registro in registros.entries)
          RelatoEnviado(
            id: IdentificadorRelato(registro.key),
            enviadoEm: registro.value,
          ),
      ]..sort((a, b) => b.enviadoEm.compareTo(a.enviadoEm));
      return Success(relatos);
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
