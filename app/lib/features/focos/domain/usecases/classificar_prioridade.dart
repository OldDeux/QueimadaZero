import 'dart:math' as math;

import '../entities/foco.dart';
import '../entities/prioridade_foco.dart';

/// O que se sabe em volta do foco, além do próprio foco.
///
/// Os campos que ficam `null` são os que ainda não têm fonte. Eles saem da
/// conta e o peso deles é dividido entre os outros fatores.
final class ContextoPrioridade {
  const ContextoPrioridade({
    required this.distanciaKm,
    this.indiceQualidadeAr,
    this.denuncias,
  });

  /// Distância da pessoa até o foco.
  final double distanciaKm;

  /// Índice US AQI (0 a 500) onde a pessoa está.
  final int? indiceQualidadeAr;

  /// Quantos relatos de fumaça foram agrupados com este foco (#24).
  final int? denuncias;
}

/// Classifica a importância de um foco para a pessoa (#23).
///
/// Cada fator vira uma nota de 0 a 1, e a pontuação é a média ponderada das
/// notas dos fatores conhecidos. A fórmula e o motivo de cada peso estão em
/// `docs/prioridade-focos.md`.
abstract final class ClassificarPrioridade {
  static const pesoDistancia = 0.40;
  static const pesoOcupacao = 0.20;
  static const pesoQualidadeAr = 0.15;
  static const pesoDenuncias = 0.15;
  static const pesoRisco = 0.10;

  /// Até esta distância, a nota da distância é a máxima.
  static const distanciaMinimaKm = 2.0;

  /// A partir desta distância, a nota da distância é zero. É o raio da
  /// busca de focos.
  static const distanciaMaximaKm = 30.0;

  /// O AQI "ruim" (201 em diante) já dá a nota máxima.
  static const qualidadeArMaxima = 200;

  static const limiteAlta = 0.6;
  static const limiteMedia = 0.35;

  static PrioridadeFoco classificar(Foco foco, ContextoPrioridade contexto) {
    final notas = <(double, double)>[
      (pesoDistancia, notaDistancia(contexto.distanciaKm)),
      if (notaOcupacao(foco.ocupacao) case final nota?) (pesoOcupacao, nota),
      if (contexto.indiceQualidadeAr case final indice?)
        (pesoQualidadeAr, notaQualidadeAr(indice)),
      if (contexto.denuncias case final denuncias?)
        (pesoDenuncias, notaDenuncias(denuncias)),
      if (notaRisco(foco.risco) case final nota?) (pesoRisco, nota),
    ];
    final pesoTotal = notas.fold(0.0, (soma, n) => soma + n.$1);
    final pontuacao =
        notas.fold(0.0, (soma, n) => soma + n.$1 * n.$2) / pesoTotal;

    final nivel = pontuacao >= limiteAlta
        ? NivelPrioridade.alta
        : pontuacao >= limiteMedia
        ? NivelPrioridade.media
        : NivelPrioridade.baixa;
    return PrioridadeFoco(nivel: nivel, pontuacao: pontuacao);
  }

  /// 1 até 2 km, caindo em linha reta até 0 nos 30 km.
  static double notaDistancia(double km) {
    final nota =
        (distanciaMaximaKm - km) / (distanciaMaximaKm - distanciaMinimaKm);
    return nota.clamp(0.0, 1.0);
  }

  static double? notaOcupacao(OcupacaoSolo ocupacao) => switch (ocupacao) {
    OcupacaoSolo.desconhecida => null,
    OcupacaoSolo.vegetacaoNativa => 0.0,
    OcupacaoSolo.rural => 0.5,
    OcupacaoSolo.urbana => 1.0,
  };

  static double notaQualidadeAr(int indice) =>
      (indice / qualidadeArMaxima).clamp(0.0, 1.0);

  /// Cada relato a mais conta metade do anterior: 1 relato vale 0,5,
  /// 2 valem 0,75 e 3 valem 0,875.
  static double notaDenuncias(int denuncias) =>
      denuncias <= 0 ? 0.0 : 1 - math.pow(0.5, denuncias).toDouble();

  static double? notaRisco(NivelRisco risco) => switch (risco) {
    NivelRisco.desconhecido => null,
    NivelRisco.baixo => 0.25,
    NivelRisco.moderado => 0.5,
    NivelRisco.alto => 0.75,
    NivelRisco.critico => 1.0,
  };
}
