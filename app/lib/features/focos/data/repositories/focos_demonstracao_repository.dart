import '../../../../core/result.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/repositories/focos_repository.dart';
import '../datasources/focos_demonstracao_datasource.dart';

/// [FocosRepository] com os focos de exemplo, usado quando o app é gerado
/// com `--dart-define=FOCOS_DEMONSTRACAO=true`.
class FocosDemonstracaoRepository implements FocosRepository {
  const FocosDemonstracaoRepository();

  @override
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area) async {
    return Success(
      FocosAtivos(
        focos: await const FocosDemonstracaoDataSource().carregar(),
        atualizadoEm: DateTime.now(),
      ),
    );
  }
}
