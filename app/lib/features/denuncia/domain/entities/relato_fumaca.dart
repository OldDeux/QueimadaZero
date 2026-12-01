/// Relato de fumaça enviado por alguém, como chega para o agrupamento (#24).
///
/// A posição é a de quem relatou, e não a do fogo: a pessoa vê a fumaça de
/// longe.
final class RelatoFumaca {
  const RelatoFumaca({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.enviadoEm,
  });

  /// O mesmo `IdentificadorRelato` usado como id no Firestore (#26).
  final String id;
  final double latitude;
  final double longitude;
  final DateTime enviadoEm;
}

/// Relatos que tratam da mesma ocorrência.
final class GrupoRelatos {
  const GrupoRelatos({
    required this.latitude,
    required this.longitude,
    required this.relatos,
    this.focoId,
  });

  /// Centro do grupo: a média das posições dos relatos.
  final double latitude;
  final double longitude;

  /// Do mais antigo para o mais novo.
  final List<RelatoFumaca> relatos;

  /// Foco do INPE ligado ao grupo, ou `null` se o satélite ainda não viu
  /// nada perto.
  final String? focoId;

  int get quantidade => relatos.length;

  DateTime get ultimoEm => relatos.last.enviadoEm;
}

/// Resultado do agrupamento.
final class RelatosAgrupados {
  const RelatosAgrupados({required this.grupos});

  final List<GrupoRelatos> grupos;

  /// Quantos relatos cada foco do INPE recebeu, pelo id do foco. Alimenta a
  /// prioridade (#23).
  Map<String, int> get relatosPorFoco {
    final contagem = <String, int>{};
    for (final grupo in grupos) {
      if (grupo.focoId case final id?) {
        contagem[id] = (contagem[id] ?? 0) + grupo.quantidade;
      }
    }
    return contagem;
  }

  /// Grupos sem foco do INPE por perto: fumaça que só as pessoas viram.
  List<GrupoRelatos> get semFoco =>
      grupos.where((grupo) => grupo.focoId == null).toList();
}
