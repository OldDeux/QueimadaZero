import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/qualidade_ar.dart';
import 'cores_do_ceu.dart';

/// Barra com as 5 faixas da escala e um marcador na faixa atual.
///
/// O card da Home usa só a barra. A aba "Qualidade do ar" mostra também o
/// nome de cada faixa embaixo, com o nível atual em negrito.
class EscalaQualidadeAr extends StatelessWidget {
  const EscalaQualidadeAr({
    super.key,
    required this.nivel,
    this.mostrarNomes = false,
  });

  final NivelQualidadeAr nivel;
  final bool mostrarNomes;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.labelSmall;
    // O nível já é lido no texto do card, então a barra fica fora do leitor
    // de tela.
    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final faixa in NivelQualidadeAr.values) ...[
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: 14,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: faixa.cor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        if (faixa == nivel)
                          Container(
                            width: 4,
                            decoration: BoxDecoration(
                              color: AppColors.preto,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (mostrarNomes) ...[
                    const SizedBox(height: 4),
                    Text(
                      faixa.rotulo,
                      textAlign: TextAlign.center,
                      style: estilo?.copyWith(
                        color: faixa == nivel
                            ? AppColors.preto
                            : AppColors.cinza,
                        fontWeight: faixa == nivel
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (faixa != NivelQualidadeAr.values.last) const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }
}
