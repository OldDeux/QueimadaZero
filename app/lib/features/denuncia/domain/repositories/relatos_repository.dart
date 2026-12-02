import '../../../../core/result.dart';
import '../../../focos/domain/entities/area_busca.dart';
import '../entities/relato_fumaca.dart';

/// Relatos de fumaça de todas as pessoas, para agrupar (#24).
///
/// A fonte real é o Firestore (#26). Até lá, só existe a de demonstração.
abstract interface class RelatosRepository {
  /// Relatos enviados dentro da [area].
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area);
}
