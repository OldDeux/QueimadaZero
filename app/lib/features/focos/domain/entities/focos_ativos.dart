import 'foco.dart';

/// Resultado de uma busca de focos, com a hora em que os dados foram obtidos.
final class FocosAtivos {
  const FocosAtivos({
    required this.focos,
    required this.atualizadoEm,
    this.doCache = false,
  });

  final List<Foco> focos;

  /// Quando os dados vieram do INPE. Mostrado na tela, para a pessoa saber
  /// se a informação é recente.
  final DateTime atualizadoEm;

  /// `true` quando o INPE falhou e os dados são os da última consulta salva.
  final bool doCache;
}
