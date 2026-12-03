import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../entities/qualidade_ar.dart';
import '../repositories/qualidade_ar_repository.dart';

/// Busca a qualidade do ar atual numa posição.
class BuscarQualidadeAr implements UseCase<QualidadeAr, Posicao> {
  const BuscarQualidadeAr(this._repository);

  final QualidadeArRepository _repository;

  @override
  Future<Result<QualidadeAr>> call(Posicao posicao) =>
      _repository.buscarAtual(posicao);
}
