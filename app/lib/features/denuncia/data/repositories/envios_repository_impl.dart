import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/repositories/envios_repository.dart';
import '../datasources/envios_local_datasource.dart';

/// [EnviosRepository] guardado no celular.
class EnviosRepositoryImpl implements EnviosRepository {
  EnviosRepositoryImpl(this._local, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final EnviosLocalDataSource _local;
  final DateTime Function() _agora;

  /// Quantos envios ficam guardados. Os mais antigos saem primeiro. É muito
  /// mais do que uma pessoa relata, e um relato antigo da fila já teria sido
  /// enviado bem antes.
  static const limite = 200;

  @override
  Future<Result<bool>> jaEnviado(IdentificadorRelato id) =>
      _tentar(() async => (await _local.lerEnvios()).containsKey(id.valor));

  @override
  Future<Result<void>> registrarEnvio(IdentificadorRelato id) =>
      _tentar(() async {
        final envios = await _local.lerEnvios();
        envios[id.valor] = _agora();
        final maisNovos = envios.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        await _local.gravarEnvios(Map.fromEntries(maisNovos.take(limite)));
      });

  Future<Result<T>> _tentar<T>(Future<T> Function() acao) async {
    try {
      return Success(await acao());
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
