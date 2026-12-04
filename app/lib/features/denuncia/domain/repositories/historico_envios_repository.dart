import '../../../../core/result.dart';
import '../entities/identificador_relato.dart';
import '../entities/relato_enviado.dart';
import '../entities/relato_pendente.dart';

/// Consulta local dos envios registrados pela fila, sem acessar o servidor.
abstract interface class HistoricoEnviosRepository {
  /// Do envio mais novo para o mais antigo, com os detalhes quando houver.
  Future<Result<List<RelatoEnviado>>> listar();

  /// Guarda a posição, a hora e a descrição do relato que acabou de ser
  /// enviado (#82). Não guarda a foto.
  Future<Result<void>> guardarDetalhes(RelatoPendente relato);

  /// Anota que o relato [id] foi confirmado, para continuar confirmado
  /// depois que sair do agrupamento.
  Future<Result<void>> marcarConfirmado(IdentificadorRelato id, DateTime em);

  /// Exclui do histórico local sem remover a proteção contra duplicidade.
  Future<Result<void>> excluir(IdentificadorRelato id);
}
