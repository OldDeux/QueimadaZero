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

/// O que existe no lugar do foco, segundo o mapa de vegetação que o INPE
/// cruza com cada detecção. Usado na prioridade (#23) como sinal de gente
/// por perto, da área sem ocupação à cidade.
///
/// [desconhecida] é usado quando a fonte não informa.
enum OcupacaoSolo {
  desconhecida('Não informada'),
  vegetacaoNativa('Vegetação nativa'),
  rural('Lavoura ou pasto'),
  urbana('Área urbana ou construída');

  const OcupacaoSolo(this.rotulo);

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
    this.ocupacao = OcupacaoSolo.desconhecida,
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

  /// O que existe no lugar do foco.
  final OcupacaoSolo ocupacao;
}
