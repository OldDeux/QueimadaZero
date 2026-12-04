import 'foco.dart';
import 'vento.dart';

/// Resultado de uma busca de focos, com a hora em que os dados foram obtidos.
final class FocosAtivos {
  const FocosAtivos({
    required this.focos,
    required this.atualizadoEm,
    this.doCache = false,
    this.atualizando = false,
    this.vento,
  });

  final List<Foco> focos;

  /// Quando os dados vieram do INPE. Mostrado na tela, para a pessoa saber
  /// se a informação é recente.
  final DateTime atualizadoEm;

  /// `true` quando os dados vieram do armazenamento local.
  final bool doCache;

  /// Dado salvo exibido enquanto a nova consulta está em andamento (#18).
  final bool atualizando;

  /// Vento no lugar da busca, na hora da consulta. Fica `null` quando a
  /// fonte do vento falhou. Serve para estimar a fumaça quando os focos não
  /// atualizam (#25).
  final Vento? vento;
}
