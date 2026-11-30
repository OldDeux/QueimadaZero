import '../../../../core/result.dart';
import '../../domain/entities/foco.dart';
import '../../domain/repositories/focos_repository.dart';
import '../datasources/focos_demonstracao_datasource.dart';

/// [FocosRepository] provisório até a issue #16 ligar a API do INPE.
///
/// Sem a demonstração ligada, não devolve nenhum foco: o app nunca mostra
/// um foco inventado como se fosse real.
class FocosRepositoryProvisorio implements FocosRepository {
  const FocosRepositoryProvisorio({
    this.demonstracao = FocosDemonstracaoDataSource.ativa,
  });

  final bool demonstracao;

  @override
  Future<Result<List<Foco>>> listarFocosAtivos() async {
    if (!demonstracao) return const Success([]);
    return Success(await const FocosDemonstracaoDataSource().carregar());
  }
}
