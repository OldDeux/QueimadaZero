import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/async_value_view.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/alerta_proximidade.dart';
import '../providers/alertas_providers.dart';

/// Histórico dos alertas de proximidade guardados no dispositivo (#14).
class AlertasPage extends ConsumerWidget {
  const AlertasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alertas')),
      body: SafeArea(
        child: AsyncValueView(
          value: ref.watch(alertasProvider),
          onRetry: () => ref.invalidate(alertasProvider),
          data: (alertas) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Alertas da sua região',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Acompanhe aqui os avisos sobre queimadas e fumaça perto de você.',
              ),
              const SizedBox(height: 16),
              const Text(
                'O histórico fica salvo neste dispositivo, mesmo sem internet.',
              ),
              const SizedBox(height: 20),
              if (alertas.isEmpty)
                const _EstadoVazio()
              else ...[
                Semantics(
                  header: true,
                  child: Text(
                    'Histórico de alertas',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                for (final alerta in alertas) _AlertaCard(alerta: alerta),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        child: Column(
          children: [
            const Icon(
              Icons.notifications_none_outlined,
              size: 48,
              color: AppColors.laranjaEscuro,
            ),
            const SizedBox(height: 12),
            Text(
              'Nenhum alerta recebido',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Quando houver alertas de proximidade, eles aparecerão aqui.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertaCard extends StatelessWidget {
  const _AlertaCard({required this.alerta});

  final AlertaProximidade alerta;

  @override
  Widget build(BuildContext context) {
    final distancia = Formatacao.distancia(alerta.distanciaKm);
    final local = alerta.local;
    final prioridade = alerta.prioridade;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(
          alerta.visto
              ? Icons.notifications_none_outlined
              : Icons.notifications_active_outlined,
          color: AppColors.laranjaEscuro,
        ),
        title: Text(
          alerta.fumacaEstimada
              ? 'Fumaça de queimada próxima'
              : 'Foco de queimada próximo',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 4),
            if (local != null) Text(local),
            Text(
              alerta.fumacaEstimada
                  ? 'Fumaça estimada a $distancia'
                  : 'Distância: $distancia',
            ),
            Text('Risco: ${alerta.risco.rotulo}'),
            if (prioridade != null) Text('Prioridade: ${prioridade.rotulo}'),
            Text(Formatacao.dia(alerta.recebidoEm)),
            const SizedBox(height: 4),
            Text(
              alerta.visto ? 'Visto' : 'Novo alerta',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Rotas.alerta(alerta.focoId)),
      ),
    );
  }
}
