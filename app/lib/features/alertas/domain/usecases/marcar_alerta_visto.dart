import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/alertas_repository.dart';

/// Marca o alerta do foco informado como visto.
class MarcarAlertaVisto implements UseCase<void, String> {
  const MarcarAlertaVisto(this._repository);

  final AlertasRepository _repository;

  @override
  Future<Result<void>> call(String focoId) =>
      _repository.marcarComoVisto(focoId);
}
