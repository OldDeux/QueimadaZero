import '../../../../core/result.dart';
import '../entities/foco.dart';

/// Contrato dos focos de queimada ativos.
///
/// A implementação com a API do INPE é da issue #16.
abstract interface class FocosRepository {
  Future<Result<List<Foco>>> listarFocosAtivos();
}
