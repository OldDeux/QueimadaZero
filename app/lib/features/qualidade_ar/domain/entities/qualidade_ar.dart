/// Níveis de qualidade do ar, da melhor para a pior.
///
/// São os 5 níveis e nomes do protótipo e do IQAr brasileiro. O número vem
/// da Open-Meteo no padrão US AQI, então as faixas abaixo convertem o índice
/// para esses 5 níveis.
enum NivelQualidadeAr {
  boa('Boa', 'Pode fazer atividades ao ar livre normalmente.', [
    'Aproveite para fazer atividades ao ar livre',
    'Deixe a casa ventilada',
    'Fique de olho nos alertas de queimada',
  ]),
  moderada(
    'Moderada',
    'Quem tem problema respiratório pode sentir desconforto.',
    [
      'Evite exercícios ao ar livre',
      'Beba bastante água',
      'Crianças e idosos: atenção redobrada',
    ],
  ),
  ruim('Ruim', 'Evite atividades ao ar livre e feche as janelas.', [
    'Evite atividades ao ar livre',
    'Feche portas e janelas',
    'Deixe o remédio da asma por perto',
  ]),
  muitoRuim(
    'Muito ruim',
    'Fique em casa e use máscara PFF2 se precisar sair.',
    [
      'Fique em casa o máximo possível',
      'Use máscara PFF2 se precisar sair',
      'Feche portas e janelas',
    ],
  ),
  pessima('Péssima', 'Não saia de casa. Procure ajuda se tiver falta de ar.', [
    'Não saia de casa',
    'Vede as frestas das janelas com pano úmido',
    'Procure atendimento se tiver falta de ar',
  ]);

  const NivelQualidadeAr(this.rotulo, this.orientacao, this.cuidados);

  final String rotulo;

  /// O que fazer nesse nível, em uma frase curta.
  final String orientacao;

  /// Os 3 cuidados de "O que fazer agora", na aba Qualidade do ar (#17).
  final List<String> cuidados;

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
    this.atualizando = false,
  });

  /// Índice US AQI, de 0 a 500.
  final int indice;

  /// Partículas finas, em µg/m³.
  final double pm25;

  /// Hora da medição, em UTC.
  final DateTime atualizadoEm;

  /// `true` quando os dados vieram do armazenamento local.
  final bool doCache;

  /// Dado salvo exibido enquanto a nova consulta está em andamento (#18).
  final bool atualizando;

  NivelQualidadeAr get nivel => NivelQualidadeAr.doIndice(indice);
}
