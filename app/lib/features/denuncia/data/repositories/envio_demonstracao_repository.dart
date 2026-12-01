import '../../../../core/result.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/repositories/fila_relatos_repository.dart';

/// Envio de mentira, para ver a fila (#29) funcionando antes do Firestore
/// (#26).
///
/// Só é usado com `--dart-define=FOCOS_DEMONSTRACAO=true`. A fila só chama o
/// envio quando o celular diz que tem conexão, então desligar a rede segura
/// os relatos na fila e religar faz eles saírem.
class EnvioDemonstracaoRepository implements EnvioRelatosRepository {
  const EnvioDemonstracaoRepository();

  @override
  Future<Result<void>> enviar(RelatoPendente relato) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return const Success(null);
  }
}
