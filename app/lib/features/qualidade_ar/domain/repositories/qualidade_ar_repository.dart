import '../../../../core/result.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../entities/qualidade_ar.dart';

/// Contrato do repositório de qualidade do ar.
abstract interface class QualidadeArRepository {
  /// Qualidade do ar atual na [posicao].
  ///
  /// Se a API falhar, devolve o último dado salvo perto dali, com
  /// [QualidadeAr.doCache] ligado. Sem nada salvo, devolve a falha.
  Future<Result<QualidadeAr>> buscarAtual(Posicao posicao);
}
