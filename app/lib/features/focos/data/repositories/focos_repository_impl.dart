import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/geo/distancia.dart';
import '../../../../core/result.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/vento.dart';
import '../../domain/repositories/focos_repository.dart';
import '../datasources/focos_local_datasource.dart';
import '../datasources/focos_remote_datasource.dart';
import '../datasources/vento_remote_datasource.dart';

/// [FocosRepository] com a API do INPE e a última busca salva como reserva.
///
/// Busca também o vento ([VentoRemoteDataSource]) e o guarda com os focos,
/// para estimar a fumaça quando o INPE não atualizar (#25).
class FocosRepositoryImpl implements FocosRepository, FocosCacheRepository {
  FocosRepositoryImpl(
    this._remoto,
    this._local, {
    this._vento,
    DateTime Function()? agora,
  }) : _agora = agora ?? DateTime.now;

  final FocosRemoteDataSource _remoto;
  final FocosLocalDataSource _local;
  final VentoRemoteDataSource? _vento;
  final DateTime Function() _agora;

  /// Um foco conta como ativo se foi detectado nas últimas 24 horas. O INPE
  /// entrega as últimas 48 horas.
  static const janelaAtivo = Duration(hours: 24);

  @override
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area) async {
    try {
      final agora = _agora();
      final vento = _buscarVento(area);
      final focos = await _remoto.buscarFocos(area);
      final resultado = FocosAtivos(
        focos: _ativosNaArea(focos, area, agora),
        atualizadoEm: agora,
        vento: await vento,
      );
      await _salvar(area, resultado);
      return Success(resultado);
    } on NetworkException catch (e) {
      return _doCache(area, NetworkFailure(e.message));
    } on ServerException catch (e) {
      return _doCache(area, ServerFailure(e.message));
    } catch (_) {
      return _doCache(area, const UnexpectedFailure());
    }
  }

  /// O vento é um extra: se falhar, os focos aparecem do mesmo jeito, só
  /// sem estimativa da fumaça.
  Future<Vento?> _buscarVento(AreaBusca area) async {
    try {
      return await _vento?.buscarVento(area);
    } catch (_) {
      return null;
    }
  }

  /// O retângulo pedido ao INPE é maior que o círculo da área, e a camada
  /// traz 48 horas. Aqui ficam só os focos ativos dentro do raio.
  List<Foco> _ativosNaArea(List<Foco> focos, AreaBusca area, DateTime agora) {
    final limite = agora.subtract(janelaAtivo);
    return [
      for (final foco in focos)
        if (foco.detectadoEm.isAfter(limite) &&
            distanciaEmKm(
                  area.latitude,
                  area.longitude,
                  foco.latitude,
                  foco.longitude,
                ) <=
                area.raioKm)
          foco,
    ];
  }

  /// Uma falha ao salvar não impede de mostrar os focos que acabaram de
  /// chegar.
  Future<void> _salvar(AreaBusca area, FocosAtivos focos) async {
    try {
      await _local.salvarBusca(FocosSalvos(area: area, focos: focos));
    } on CacheException {
      // Sem cache, a próxima falha do INPE mostra o erro na tela.
    }
  }

  Future<Result<FocosAtivos>> _doCache(AreaBusca area, Failure falha) async {
    final salvo = await lerCache(area);
    return salvo == null ? Failed(falha) : Success(salvo);
  }

  /// Lê os dados locais antes ou depois de consultar a rede (#18).
  @override
  Future<FocosAtivos?> lerCache(AreaBusca area) async {
    try {
      final salva = await _local.lerUltimaBusca();
      if (salva == null || !_cobre(salva.area, area)) return null;
      return FocosAtivos(
        focos: salva.focos.focos,
        atualizadoEm: salva.focos.atualizadoEm,
        doCache: true,
        vento: salva.focos.vento,
      );
    } on CacheException {
      return null;
    }
  }

  /// A área salva serve se o centro da nova estiver a até metade do raio
  /// dela, para ainda cobrir o raio do alerta em volta da pessoa.
  bool _cobre(AreaBusca salva, AreaBusca nova) =>
      distanciaEmKm(
        salva.latitude,
        salva.longitude,
        nova.latitude,
        nova.longitude,
      ) <=
      salva.raioKm / 2;
}
