import '../entities/identificador_relato.dart';
import '../entities/relato_enviado.dart';
import '../entities/relato_fumaca.dart';
import '../entities/status_relato.dart';
import 'agrupar_relatos.dart';

/// Decide o status de um relato enviado (#82).
///
/// * **Confirmado:** o relato está num grupo (#24) ligado a um foco do INPE
///   ou com outros relatos, ou já tinha sido confirmado antes.
/// * **Não confirmado:** passou o [prazo] sem confirmação.
/// * **Enviado:** ainda dentro do prazo, esperando.
///
/// O agrupamento usa as `ocorrencias` do Firestore (#26), que incluem os
/// relatos da própria pessoa. Por isso dá para achar o relato pelo id.
abstract final class StatusRelatos {
  /// O mesmo tempo que um relato fica no agrupamento.
  static const prazo = AgruparRelatos.janelaAtiva;

  static StatusRelato classificar(
    RelatoEnviado relato,
    RelatosAgrupados? agrupados,
    DateTime agora,
  ) {
    if (relato.detalhes?.confirmadoEm != null ||
        confirmadoPeloGrupo(relato.id, agrupados)) {
      return StatusRelato.confirmado;
    }
    if (agora.difference(relato.relatadoEm) > prazo) {
      return StatusRelato.naoConfirmado;
    }
    return StatusRelato.enviado;
  }

  /// Se o relato [id] está num grupo com foco do INPE ou com mais relatos.
  static bool confirmadoPeloGrupo(
    IdentificadorRelato id,
    RelatosAgrupados? agrupados,
  ) {
    final grupo = agrupados?.grupos
        .where((g) => g.relatos.any((relato) => relato.id == id.valor))
        .firstOrNull;
    return grupo != null && (grupo.focoId != null || grupo.quantidade > 1);
  }
}
