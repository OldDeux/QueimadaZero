import '../../../../core/result.dart';
import '../entities/identificador_relato.dart';
import '../entities/relato_pendente.dart';

/// Relatos guardados no celular esperando envio (#29).
abstract interface class FilaRelatosRepository {
  /// Do mais antigo para o mais novo.
  Future<Result<List<RelatoPendente>>> listar();

  /// Põe o relato no fim da fila, ou atualiza o que tem o mesmo id.
  Future<Result<void>> salvar(RelatoPendente relato);

  Future<Result<void>> remover(IdentificadorRelato id);
}

/// Envia um relato ao servidor. A implementação real grava no Firestore
/// (#26).
abstract interface class EnvioRelatosRepository {
  /// Devolve `NetworkFailure` sem conexão.
  Future<Result<void>> enviar(RelatoPendente relato);
}
