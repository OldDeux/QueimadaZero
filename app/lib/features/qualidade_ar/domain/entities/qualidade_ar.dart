/// Níveis de qualidade do ar, da melhor para a pior.
///
/// São os 5 níveis e nomes do protótipo e do IQAr brasileiro. O número vem
/// da Open-Meteo no padrão US AQI, então as faixas abaixo convertem o índice
/// para esses 5 níveis.
enum NivelQualidadeAr {
  boa('Boa', 'Pode fazer atividades ao ar livre normalmente.'),
  moderada(
    'Moderada',
    'Quem tem problema respiratório pode sentir desconforto.',
  ),
  ruim('Ruim', 'Evite atividades ao ar livre e feche as janelas.'),
  muitoRuim('Muito ruim', 'Fique em casa e use máscara PFF2 se precisar sair.'),
  pessima('Péssima', 'Não saia de casa. Procure ajuda se tiver falta de ar.');

  const NivelQualidadeAr(this.rotulo, this.orientacao);

  final String rotulo;

  /// O que fazer nesse nível, em uma frase curta.
  final String orientacao;

  /// Converte o índice US AQI (0 a 500) para um dos 5 níveis.
  static NivelQualidadeAr doIndice(int indice) {
    if (indice <= 50) return boa;
    if (indice <= 100) return moderada;
    if (indice <= 150) return ruim;
    if (indice <= 200) return muitoRuim;
    return pessima;
  }
}

/// Qualidade do ar atual num lugar.
class QualidadeAr {
  const QualidadeAr({
    required this.indice,
    required this.pm25,
    required this.atualizadoEm,
    this.doCache = false,
  });

  /// Índice US AQI, de 0 a 500.
  final int indice;

  /// Partículas finas, em µg/m³.
  final double pm25;

  /// Hora da medição, em UTC.
  final DateTime atualizadoEm;

  /// `true` quando a API falhou e este é o último dado salvo no celular.
  final bool doCache;

  NivelQualidadeAr get nivel => NivelQualidadeAr.doIndice(indice);
}
