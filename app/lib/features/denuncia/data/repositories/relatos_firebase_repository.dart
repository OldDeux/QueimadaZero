import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/geo/distancia.dart';
import '../../../../core/result.dart';
import '../../../focos/domain/entities/area_busca.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/repositories/relatos_repository.dart';
import '../../domain/usecases/agrupar_relatos.dart';
import '../datasources/denuncia_remote_datasource.dart';

/// Relatos de todas as pessoas, lidos das `ocorrencias` do Firestore (#26).
///
/// O Firestore não busca por raio, então a leitura traz as ocorrências das
/// últimas 24 horas (a mesma janela do agrupamento, #24) e o filtro da área
/// é feito aqui. Assim não precisa de índice composto nem de mudar as
/// regras.
class RelatosFirebaseRepository implements RelatosRepository {
  RelatosFirebaseRepository(this._remoto, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final DenunciaRemoteDataSource _remoto;
  final DateTime Function() _agora;

  @override
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area) async {
    try {
      final desde = _agora().subtract(AgruparRelatos.janelaAtiva);
      final relatos = await _remoto.ocorrenciasDesde(desde);
      return Success([
        for (final relato in relatos)
          if (distanciaEmKm(
                area.latitude,
                area.longitude,
                relato.latitude,
                relato.longitude,
              ) <=
              area.raioKm)
            relato,
      ]);
    } on NetworkException catch (e) {
      return Failed(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Failed(ServerFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
