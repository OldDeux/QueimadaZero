/// Nível de risco de fogo na região do foco, do mais leve ao mais grave.
///
/// [desconhecido] é usado quando a fonte não informa o risco.
enum NivelRisco {
  desconhecido('Indefinido'),
  baixo('Baixo'),
  moderado('Moderado'),
  alto('Alto'),
  critico('Crítico');

  const NivelRisco(this.rotulo);

  /// Nome escrito do nível, para não depender só da cor.
  final String rotulo;
}

/// Foco de queimada ativo.
final class Foco {
  const Foco({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.risco,
    required this.detectadoEm,
    this.local,
  });

  /// Identifica o mesmo foco entre uma consulta e outra. É usado para não
  /// alertar duas vezes sobre o mesmo evento.
  final String id;
  final double latitude;
  final double longitude;
  final NivelRisco risco;
  final DateTime detectadoEm;

  /// Bairro ou município, quando a fonte informa.
  final String? local;
}
