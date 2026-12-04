import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/geo/distancia.dart';
import '../../../../core/result.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../../domain/entities/qualidade_ar.dart';
import '../../domain/repositories/qualidade_ar_repository.dart';
import '../datasources/qualidade_ar_local_datasource.dart';
import '../datasources/qualidade_ar_remote_datasource.dart';

/// [QualidadeArRepository] com a Open-Meteo e o último dado salvo como
/// reserva, como no repositório dos focos.
class QualidadeArRepositoryImpl
    implements QualidadeArRepository, QualidadeArCacheRepository {
  const QualidadeArRepositoryImpl(this._remoto, this._local);

  final QualidadeArRemoteDataSource _remoto;
  final QualidadeArLocalDataSource _local;

  /// O dado salvo só serve se foi medido até esta distância. A grade do CAMS
  /// tem uns 40 km, então perto disso o ar costuma ser o mesmo.
  static const raioDoCacheKm = 20.0;

  @override
  Future<Result<QualidadeAr>> buscarAtual(Posicao posicao) async {
    try {
      final qualidade = await _remoto.buscar(posicao);
      await _salvar(posicao, qualidade);
      return Success(qualidade);
    } on NetworkException catch (e) {
      return _doCache(posicao, NetworkFailure(e.message));
    } on ServerException catch (e) {
      return _doCache(posicao, ServerFailure(e.message));
    } catch (_) {
      return _doCache(posicao, const UnexpectedFailure());
    }
  }

  /// Uma falha ao salvar não impede de mostrar o dado que acabou de chegar.
  Future<void> _salvar(Posicao posicao, QualidadeAr qualidade) async {
    try {
      await _local.salvar(
        QualidadeArSalva(
          latitude: posicao.latitude,
          longitude: posicao.longitude,
          qualidade: qualidade,
        ),
      );
    } on CacheException {
      // Sem cache, a próxima falha da API mostra o erro na tela.
    }
  }

  Future<Result<QualidadeAr>> _doCache(Posicao posicao, Failure falha) async {
    final salvo = await lerCache(posicao);
    return salvo == null ? Failed(falha) : Success(salvo);
  }

  /// Lê o dado da região antes de qualquer consulta à rede (#18).
  @override
  Future<QualidadeAr?> lerCache(Posicao posicao) async {
    try {
      final salva = await _local.lerUltima();
      if (salva == null ||
          distanciaEmKm(
                salva.latitude,
                salva.longitude,
                posicao.latitude,
                posicao.longitude,
              ) >
              raioDoCacheKm) {
        return null;
      }
      final qualidade = salva.qualidade;
      return QualidadeAr(
        indice: qualidade.indice,
        pm25: qualidade.pm25,
        atualizadoEm: qualidade.atualizadoEm,
        doCache: true,
      );
    } on CacheException {
      return null;
    }
  }
}
