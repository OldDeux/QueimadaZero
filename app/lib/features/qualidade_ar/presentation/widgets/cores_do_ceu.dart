import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/qualidade_ar.dart';

/// "Cor do céu" de cada nível de qualidade do ar, igual à escala do protótipo
/// (tela "Qualidade do ar"): verde para o ar bom e, quanto pior o ar, mais
/// laranja, vermelho e escuro.
///
/// O verde só aparece para o ar bom, como pede `docs/justificativas.md`. Os
/// pares de cor têm contraste suficiente (ver `cores_do_ceu_test.dart`).
extension CoresDoCeu on NivelQualidadeAr {
  /// Cor do nível na escala e no fundo do ícone.
  Color get cor => switch (this) {
    NivelQualidadeAr.boa => AppColors.verde,
    NivelQualidadeAr.moderada => const Color(0xFFFB923C),
    NivelQualidadeAr.ruim => AppColors.laranja,
    NivelQualidadeAr.muitoRuim => AppColors.vermelho,
    NivelQualidadeAr.pessima => const Color(0xFF9B1C14),
  };

  /// Cor do nome do nível escrito sobre o card branco (contraste AA).
  Color get corTexto => switch (this) {
    NivelQualidadeAr.boa => AppColors.verde,
    NivelQualidadeAr.moderada => const Color(0xFF9A3412),
    NivelQualidadeAr.ruim => AppColors.laranjaEscuro,
    NivelQualidadeAr.muitoRuim => AppColors.vermelho,
    NivelQualidadeAr.pessima => const Color(0xFF9B1C14),
  };

  /// Cor do ícone sobre a [cor] do nível.
  Color get corIcone =>
      this == NivelQualidadeAr.moderada ? AppColors.preto : AppColors.branco;
}
