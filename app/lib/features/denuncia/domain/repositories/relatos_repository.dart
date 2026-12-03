import '../../../../core/result.dart';
import '../../../focos/domain/entities/area_busca.dart';
import '../entities/relato_fumaca.dart';

/// Relatos de fumaça de todas as pessoas, para agrupar (#24).
///
/// A fonte real são as `ocorrencias` do Firestore (#26). No modo de
/// demonstração, são relatos de exemplo.
abstract interface class RelatosRepository {
  /// Relatos enviados dentro da [area].
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area);
}
