import '../../../../core/result.dart';
import '../entities/relato_enviado.dart';

/// Consulta local dos envios registrados pela fila, sem acessar o servidor.
abstract interface class HistoricoEnviosRepository {
  Future<Result<List<RelatoEnviado>>> listar();
}
