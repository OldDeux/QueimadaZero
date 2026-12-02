import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/async_value_view.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/alerta_proximidade.dart';
import '../../../../core/presentation/formatacao.dart';
import '../providers/alertas_providers.dart';

/// Detalhe de um alerta de proximidade, como na página 8 do protótipo.
class AlertaProximidadePage extends ConsumerWidget {
  const AlertaProximidadePage({super.key, required this.focoId});

  final String focoId;

  Future<void> _marcarComoVisto(BuildContext context, WidgetRef ref) async {
    await ref.read(marcarAlertaVistoProvider)(focoId);
    ref.invalidate(alertasProvider);
    if (!context.mounted) return;
    context.canPop() ? context.pop() : context.go(Rotas.mapa);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerta de proximidade')),
      body: AsyncValueView(
        value: ref.watch(alertasProvider),
        onRetry: () => ref.invalidate(alertasProvider),
        data: (alertas) {
          final alerta = alertas.where((a) => a.focoId == focoId).firstOrNull;
          if (alerta == null) {
            return const Center(child: Text('Este alerta não existe mais.'));
          }
          final anteriores = alertas.where((a) => a.focoId != focoId).take(5);
          // Tudo montado de uma vez: a tela é curta e o leitor de tela
          // alcança todos os botões.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Destaque(alerta: alerta),
                if (alerta.local != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Local aproximado: ${alerta.local}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.cinza),
                  ),
                ],
                const SizedBox(height: 16),
                const _Orientacao(),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.go(Rotas.mapa),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Ver no mapa'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.go(Rotas.dicas),
                  icon: const Icon(Icons.shield_outlined),
                  label: const Text('Como me proteger'),
                ),
                if (!alerta.visto) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _marcarComoVisto(context, ref),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      textStyle: Theme.of(context).textTheme.labelLarge,
                    ),
                    child: const Text('Marcar como visto'),
                  ),
                ],
                if (anteriores.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Alertas anteriores',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  for (final anterior in anteriores)
                    _AlertaAnterior(alerta: anterior),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Destaque extends StatelessWidget {
  const _Destaque({required this.alerta});

  final AlertaProximidade alerta;

  @override
  Widget build(BuildContext context) {
    const branco = TextStyle(color: AppColors.branco);
    final distancia = Formatacao.distancia(alerta.distanciaKm);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.vermelho,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (!alerta.visto)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.branco.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'NOVO ALERTA',
                style: branco.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          const SizedBox(height: 12),
          const Icon(
            Icons.local_fire_department_outlined,
            color: AppColors.branco,
            size: 40,
          ),
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              alerta.fumacaEstimada
                  ? 'Fumaça de queimada próxima'
                  : 'Foco de queimada próximo',
              textAlign: TextAlign.center,
              style: branco.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            alerta.fumacaEstimada
                ? 'A fumaça estimada pelo vento está a $distancia de você. '
                      'Sem dados novos do INPE, é uma estimativa.'
                : 'Você está a $distancia de uma queimada.',
            textAlign: TextAlign.center,
            style: branco.copyWith(fontSize: 17),
          ),
          if (alerta.prioridade case final prioridade?) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.branco,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Prioridade ${prioridade.rotulo.toLowerCase()}',
                style: const TextStyle(
                  color: AppColors.vermelho,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _Dado(titulo: 'Distância', valor: distancia),
                _Dado(titulo: 'Risco', valor: alerta.risco.rotulo),
                _Dado(
                  titulo: 'Horário',
                  valor: Formatacao.hora(alerta.recebidoEm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dado extends StatelessWidget {
  const _Dado({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            titulo,
            style: const TextStyle(color: AppColors.branco, fontSize: 13),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: AppColors.branco,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Orientacao extends StatelessWidget {
  const _Orientacao();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1EC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.laranjaEscuro),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Feche portas e janelas e evite atividades ao ar livre.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertaAnterior extends StatelessWidget {
  const _AlertaAnterior({required this.alerta});

  final AlertaProximidade alerta;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.local_fire_department_outlined),
        title: Text(
          'Risco ${alerta.risco.rotulo.toLowerCase()} na região',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            Formatacao.dia(alerta.recebidoEm),
            alerta.fumacaEstimada
                ? 'fumaça estimada a '
                      '${Formatacao.distancia(alerta.distanciaKm)}'
                : Formatacao.distancia(alerta.distanciaKm),
            if (alerta.prioridade case final prioridade?)
              'prioridade ${prioridade.rotulo.toLowerCase()}',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.pushReplacement(Rotas.alerta(alerta.focoId)),
      ),
    );
  }
}
