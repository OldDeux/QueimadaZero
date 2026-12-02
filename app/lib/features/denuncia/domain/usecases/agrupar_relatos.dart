import '../../../../core/geo/distancia.dart';
import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../focos/domain/entities/area_busca.dart';
import '../../../focos/domain/entities/foco.dart';
import '../entities/relato_fumaca.dart';
import '../repositories/relatos_repository.dart';

final class AgruparRelatosParams {
  const AgruparRelatosParams({required this.area, required this.focos});

  final AreaBusca area;

  /// Focos ativos do INPE, já agrupados (#16).
  final List<Foco> focos;
}

/// Junta os relatos de fumaça da mesma ocorrência e liga cada grupo ao foco
/// do INPE mais perto (#24).
///
/// Com isso, vários relatos do mesmo fogo viram um único marcador no mapa e
/// um único alerta, e a quantidade de relatos entra na prioridade (#23).
/// A regra completa está em `docs/agrupamento-relatos.md`.
class AgruparRelatos
    implements UseCase<RelatosAgrupados, AgruparRelatosParams> {
  const AgruparRelatos(this._repository, {DateTime Function()? agora})
    : _agora = agora ?? DateTime.now;

  final RelatosRepository _repository;
  final DateTime Function() _agora;

  /// Um relato entra no grupo se estiver a até esta distância do centro.
  /// Quem vê a mesma fumaça costuma estar no mesmo bairro.
  static const raioGrupoKm = 3.0;

  /// E se chegou até este tempo depois do último relato do grupo.
  static const janelaGrupo = Duration(hours: 6);

  /// O grupo é ligado ao foco do INPE a até esta distância do centro. É
  /// maior que o raio do grupo porque a pessoa vê a fumaça de longe.
  static const raioFocoKm = 5.0;

  /// Relatos mais antigos que isso ficam de fora, como os focos (#16).
  static const janelaAtiva = Duration(hours: 24);

  @override
  Future<Result<RelatosAgrupados>> call(AgruparRelatosParams params) async {
    final resultado = await _repository.listarRelatos(params.area);
    return switch (resultado) {
      Failed(:final failure) => Failed(failure),
      Success(:final value) => Success(
        agrupar(
          value.where(
            (relato) => _agora().difference(relato.enviadoEm) <= janelaAtiva,
          ),
          params.focos,
        ),
      ),
    };
  }

  /// Agrupa os [relatos] do mais antigo para o mais novo. Cada relato entra
  /// no primeiro grupo cujo centro está a até [raioGrupoKm] e cujo último
  /// relato veio há até [janelaGrupo]; senão, abre um grupo novo.
  static RelatosAgrupados agrupar(
    Iterable<RelatoFumaca> relatos,
    List<Foco> focos,
  ) {
    final ordenados = [...relatos]
      ..sort((a, b) => a.enviadoEm.compareTo(b.enviadoEm));
    final grupos = <List<RelatoFumaca>>[];
    for (final relato in ordenados) {
      final grupo = grupos.where((g) => _cabe(g, relato)).firstOrNull;
      if (grupo == null) {
        grupos.add([relato]);
      } else {
        grupo.add(relato);
      }
    }
    return RelatosAgrupados(
      grupos: [for (final g in grupos) _fechar(g, focos)],
    );
  }

  static GrupoRelatos _fechar(List<RelatoFumaca> grupo, List<Foco> focos) {
    final (latitude, longitude) = _centro(grupo);
    return GrupoRelatos(
      latitude: latitude,
      longitude: longitude,
      relatos: List.unmodifiable(grupo),
      focoId: _focoMaisPerto(latitude, longitude, focos),
    );
  }

  static bool _cabe(List<RelatoFumaca> grupo, RelatoFumaca relato) {
    final (latitude, longitude) = _centro(grupo);
    final perto =
        distanciaEmKm(latitude, longitude, relato.latitude, relato.longitude) <=
        raioGrupoKm;
    final recente =
        relato.enviadoEm.difference(grupo.last.enviadoEm) <= janelaGrupo;
    return perto && recente;
  }

  static (double, double) _centro(List<RelatoFumaca> grupo) => (
    grupo.map((r) => r.latitude).reduce((a, b) => a + b) / grupo.length,
    grupo.map((r) => r.longitude).reduce((a, b) => a + b) / grupo.length,
  );

  static String? _focoMaisPerto(
    double latitude,
    double longitude,
    List<Foco> focos,
  ) {
    String? maisPerto;
    var menor = raioFocoKm;
    for (final foco in focos) {
      final distancia = distanciaEmKm(
        latitude,
        longitude,
        foco.latitude,
        foco.longitude,
      );
      if (distancia <= menor) {
        menor = distancia;
        maisPerto = foco.id;
      }
    }
    return maisPerto;
  }
}
