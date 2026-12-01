/// Importância de um foco para a pessoa, da menor para a maior.
enum NivelPrioridade {
  baixa('Baixa'),
  media('Média'),
  alta('Alta');

  const NivelPrioridade(this.rotulo);

  /// Nome escrito do nível, para não depender só da cor.
  final String rotulo;
}

/// Resultado da classificação de um foco (#23).
final class PrioridadeFoco {
  const PrioridadeFoco({required this.nivel, required this.pontuacao});

  final NivelPrioridade nivel;

  /// De 0 a 1. Serve para ordenar focos do mesmo nível.
  final double pontuacao;
}
