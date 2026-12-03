import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/theme/app_colors.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/entities/qualidade_ar.dart';
import 'package:queimada_zero/features/qualidade_ar/presentation/widgets/cores_do_ceu.dart';

import '../../../core/theme/app_theme_test.dart' show contraste;

void main() {
  // O card fica na Home e é lido no sol.
  for (final nivel in NivelQualidadeAr.values) {
    test('nível "${nivel.rotulo}": nome com contraste AA no card branco', () {
      expect(
        contraste(nivel.corTexto, AppColors.branco),
        greaterThanOrEqualTo(4.5),
      );
    });

    // Ícones pedem 3:1 (WCAG para elementos gráficos).
    test('nível "${nivel.rotulo}": ícone visível sobre a cor do nível', () {
      expect(contraste(nivel.corIcone, nivel.cor), greaterThanOrEqualTo(3));
    });
  }

  test('o verde só aparece para o ar bom', () {
    final comVerde = NivelQualidadeAr.values.where(
      (n) => n.cor == AppColors.verde,
    );
    expect(comVerde, [NivelQualidadeAr.boa]);
  });
}
