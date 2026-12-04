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

  /// Emite o dado local antes de esperar a rede, e depois a atualização.
  Stream<Result<QualidadeAr>> acompanhar(Posicao posicao) async* {
    final repositorio = _repository;
    if (repositorio is QualidadeArCacheRepository) {
      final salvo = await (repositorio as QualidadeArCacheRepository).lerCache(
        posicao,
      );
      if (salvo != null) {
        yield Success(
          QualidadeAr(
            indice: salvo.indice,
            pm25: salvo.pm25,
            atualizadoEm: salvo.atualizadoEm,
            doCache: true,
            atualizando: true,
          ),
        );
      }
    }
    yield await call(posicao);
  }
}
