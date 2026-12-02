import 'dart:math' as math;

import '../../../../core/geo/distancia.dart';
import '../entities/foco.dart';
import '../entities/focos_ativos.dart';

/// Área de fumaça estimada de um foco: o trecho do foco até onde o vento
/// pode ter levado a fumaça (#25).
final class FumacaEstimada {
  const FumacaEstimada({
    required this.foco,
    required this.latitude,
    required this.longitude,
    required this.deslocamentoKm,
  });

  final Foco foco;

  /// Ponta da fumaça, para onde o vento a levou.
  final double latitude;
  final double longitude;

  /// Distância do foco até a ponta.
  final double deslocamentoKm;

  /// Menor distância de um ponto até a área de fumaça, do foco até a ponta.
  double distanciaAte(double latitude, double longitude) =>
      distanciaAteTrechoKm(
        latitude,
        longitude,
        inicio: (latitude: foco.latitude, longitude: foco.longitude),
        fim: (latitude: this.latitude, longitude: this.longitude),
      );
}

/// Estima para onde a fumaça foi quando os focos não atualizam (#25).
///
/// Com os focos salvos e o vento da última consulta, cada foco ganha uma
/// área de fumaça: do foco até o ponto aonde o vento levaria a fumaça no
/// tempo que passou. Com dados atuais, não há estimativa.
abstract final class EstimarFumaca {
  /// Depois disso, o vento já pode ter mudado demais para a estimativa
  /// valer. A área para de crescer.
  static const tempoMaximo = Duration(hours: 6);

  /// A fumaça se espalha e fica mais fraca com a distância. Mais longe que
  /// isso, a estimativa não ajuda a alertar.
  static const alcanceMaximoKm = 30.0;

  /// Áreas de fumaça pelo id do foco. Vazio quando os dados são atuais ou
  /// não há vento salvo.
  static Map<String, FumacaEstimada> estimar(
    FocosAtivos ativos,
    DateTime agora,
  ) {
    final vento = ativos.vento;
    if (!ativos.doCache || vento == null || vento.velocidadeKmh <= 0) {
      return const {};
    }
    final passou = agora.difference(ativos.atualizadoEm);
    if (passou <= Duration.zero) return const {};
    final horas =
        math.min(passou.inMinutes, tempoMaximo.inMinutes) /
        Duration.minutesPerHour;
    final deslocamento = math.min(vento.velocidadeKmh * horas, alcanceMaximoKm);

    return {
      for (final foco in ativos.focos)
        foco.id: () {
          final ponta = pontoADistancia(
            foco.latitude,
            foco.longitude,
            vento.rumoDaFumaca,
            deslocamento,
          );
          return FumacaEstimada(
            foco: foco,
            latitude: ponta.latitude,
            longitude: ponta.longitude,
            deslocamentoKm: deslocamento,
          );
        }(),
    };
  }
}
