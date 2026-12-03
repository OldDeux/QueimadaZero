import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/qualidade_ar.dart';
import '../providers/qualidade_ar_providers.dart';
import '../widgets/card_qualidade_ar.dart';

/// Índice de qualidade do ar da região.
class QualidadeArPage extends ConsumerWidget {
  const QualidadeArPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qualidade = ref.watch(qualidadeArAtualProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qualidade do ar'),
        actions: const [AcoesTopo()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CardQualidadeAr(),
              const SizedBox(height: 20),
              _InformacoesPm25(qualidade: qualidade),
              const SizedBox(height: 20),
              const _SobreOIndice(),
            ],
          ),
        ),
      ),
    );
  }
}

class _InformacoesPm25 extends StatelessWidget {
  const _InformacoesPm25({required this.qualidade});

  final AsyncValue<QualidadeAr> qualidade;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      color: AppColors.branco,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Partículas finas (MP2.5)', style: textos.titleLarge),
            const SizedBox(height: 8),
            if (qualidade.hasValue) ...[
              Text(
                '${qualidade.requireValue.pm25.toStringAsFixed(1)} µg/m³',
                style: textos.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Partículas muito pequenas que podem penetrar nos pulmões. '
                'Concentrações elevadas podem agravar problemas respiratórios.',
                style: textos.bodyMedium,
              ),
            ] else
              Text(
                qualidade.hasError
                    ? 'A concentração de MP2.5 não está disponível no momento.'
                    : 'Carregando a concentração atual de MP2.5...',
                style: textos.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}

class _SobreOIndice extends StatelessWidget {
  const _SobreOIndice();

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sobre o índice', style: textos.titleMedium),
          const SizedBox(height: 6),
          Text(
            'O AQI indica a qualidade do ar numa escala de 0 a 500. '
            'Quanto maior o valor, maior o risco à saúde. Os dados são '
            'fornecidos pela Open-Meteo (CAMS ENSEMBLE).',
            style: textos.bodyMedium?.copyWith(color: AppColors.cinza),
          ),
        ],
      ),
    );
  }
}
