import '../../../../core/geo/distancia.dart';
import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/area_busca.dart';
import '../entities/foco.dart';
import '../entities/focos_ativos.dart';
import '../repositories/focos_repository.dart';

/// Lista os focos ativos em volta de uma área, do mais recente ao mais antigo.
///
/// Os satélites detectam o mesmo fogo várias vezes: o GOES, por exemplo, a
/// cada 10 minutos, e cada detecção vem com um id diferente. Por isso, as
/// detecções a até [raioAgrupamentoKm] umas das outras viram um único foco.
/// Sem isso, a lista repetiria o mesmo fogo e o alerta (#21) avisaria de novo
/// a cada passagem do satélite.
class ListarFocosAtivos implements UseCase<FocosAtivos, AreaBusca> {
  const ListarFocosAtivos(this._repository);

  final FocosRepository _repository;

  /// Cerca do tamanho do pixel do GOES, o satélite menos preciso da lista.
  static const raioAgrupamentoKm = 2.0;

  @override
  Future<Result<FocosAtivos>> call(AreaBusca area) async {
    final resultado = await _repository.listarFocosAtivos(area);
    return switch (resultado) {
      Success(:final value) => Success(
        FocosAtivos(
          focos: agrupar(value.focos)
            ..sort((a, b) => b.detectadoEm.compareTo(a.detectadoEm)),
          atualizadoEm: value.atualizadoEm,
          doCache: value.doCache,
          vento: value.vento,
        ),
      ),
      Failed() => resultado,
    };
  }

  /// Emite o dado local primeiro e depois o resultado da atualização (#18).
  /// Mantém o agrupamento utilizado na consulta normal.
  Stream<Result<FocosAtivos>> acompanhar(AreaBusca area) async* {
    final repositorio = _repository;
    if (repositorio is FocosCacheRepository) {
      final salvo = await (repositorio as FocosCacheRepository).lerCache(area);
      if (salvo != null) {
        yield Success(
          FocosAtivos(
            focos: agrupar(salvo.focos)
              ..sort((a, b) => b.detectadoEm.compareTo(a.detectadoEm)),
            atualizadoEm: salvo.atualizadoEm,
            doCache: true,
            atualizando: true,
            vento: salvo.vento,
          ),
        );
      }
    }
    yield await call(area);
  }

  /// Junta as detecções próximas, da mais antiga à mais nova.
  ///
  /// O foco agrupado fica com o id e a posição da primeira detecção, para o
  /// id não mudar quando chegam detecções novas do mesmo fogo. Fica também
  /// com a hora da detecção mais recente, com o maior risco e com a
  /// ocupação mais habitada entre as detecções.
  static List<Foco> agrupar(List<Foco> deteccoes) {
    final ordenadas = [...deteccoes]
      ..sort((a, b) => a.detectadoEm.compareTo(b.detectadoEm));
    final grupos = <List<Foco>>[];
    for (final deteccao in ordenadas) {
      final grupo = grupos.where((g) => g.any((f) => _perto(f, deteccao)));
      if (grupo.isEmpty) {
        grupos.add([deteccao]);
      } else {
        grupo.first.add(deteccao);
      }
    }
    return [for (final grupo in grupos) _juntar(grupo)];
  }

  static bool _perto(Foco a, Foco b) =>
      distanciaEmKm(a.latitude, a.longitude, b.latitude, b.longitude) <=
      raioAgrupamentoKm;

  static Foco _juntar(List<Foco> grupo) {
    final primeira = grupo.first;
    if (grupo.length == 1) return primeira;
    return Foco(
      id: primeira.id,
      latitude: primeira.latitude,
      longitude: primeira.longitude,
      risco: grupo
          .map((f) => f.risco)
          .reduce((a, b) => a.index >= b.index ? a : b),
      detectadoEm: grupo.last.detectadoEm,
      local: grupo.map((f) => f.local).nonNulls.firstOrNull,
      ocupacao: grupo
          .map((f) => f.ocupacao)
          .reduce((a, b) => a.index >= b.index ? a : b),
    );
  }
}
