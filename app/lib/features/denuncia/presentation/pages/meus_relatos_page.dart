import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/relato_pendente.dart';
import '../providers/fila_relatos_providers.dart';

/// Histórico dos relatos. Por enquanto mostra os relatos que esperam envio
/// na fila (#29). Eles saem para o Firestore (#26) quando há internet.
class MeusRelatosPage extends ConsumerWidget {
  const MeusRelatosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fila = ref.watch(filaRelatosProvider).value ?? const [];
    final enviando = ref.watch(enviadorFilaProvider);
    final semServidor = ref.watch(envioRelatosRepositoryProvider) == null;
    final offline = ref.watch(conexaoProvider).value == false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus relatos'),
        actions: const [AcoesTopo()],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Seus relatos de fumaça',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Aqui você poderá acompanhar os relatos enviados e o status de cada um.',
            ),
            const SizedBox(height: 20),
            if (fila.isNotEmpty) ...[
              Semantics(
                header: true,
                child: Text(
                  'Esperando envio',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                semServidor
                    ? 'O envio ao servidor ainda está em desenvolvimento. '
                          'Seus relatos ficam guardados aqui até lá.'
                    : 'Saem sozinhos quando a internet voltar.',
              ),
              for (final relato in fila) _RelatoNaFila(relato: relato),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: enviando || semServidor || offline
                    ? null
                    : () =>
                          ref.read(enviadorFilaProvider.notifier).enviarAgora(),
                icon: const Icon(Icons.sync),
                label: Text(
                  enviando
                      ? 'Enviando...'
                      : offline
                      ? 'Sem conexão no momento'
                      : 'Tentar enviar agora',
                ),
              ),
              const SizedBox(height: 24),
            ] else
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 48,
                        color: AppColors.laranjaEscuro,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Nenhum relato cadastrado',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Nenhum relato esperando envio. A lista dos relatos já enviados ainda está em desenvolvimento.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Text(
              'Como funcionam os status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            const _StatusRelato(
              icone: Icons.check_circle_outline,
              titulo: 'Enviado',
              descricao: 'O relato foi transmitido com sucesso.',
              cor: AppColors.verde,
            ),
            const _StatusRelato(
              icone: Icons.schedule_outlined,
              titulo: 'Na fila',
              descricao: 'O relato aguarda conexão para ser enviado.',
              cor: AppColors.laranjaEscuro,
            ),
          ],
        ),
      ),
    );
  }
}

class _RelatoNaFila extends StatelessWidget {
  const _RelatoNaFila({required this.relato});

  final RelatoPendente relato;

  @override
  Widget build(BuildContext context) {
    final tentativas = relato.tentativas;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            relato.foto.bytes,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.square(
              dimension: 56,
              child: Icon(Icons.image_not_supported_outlined),
            ),
          ),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.schedule_outlined,
              color: AppColors.laranjaEscuro,
              size: 20,
            ),
            SizedBox(width: 6),
            Text('Na fila', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        subtitle: Text(
          [
            'Relatado ${Formatacao.dia(relato.criadoEm).toLowerCase()}',
            ?relato.descricao,
            if (tentativas > 0)
              tentativas == 1
                  ? '1 tentativa sem sucesso'
                  : '$tentativas tentativas sem sucesso',
          ].join('\n'),
        ),
      ),
    );
  }
}

class _StatusRelato extends StatelessWidget {
  const _StatusRelato({
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.cor,
  });

  final IconData icone;
  final String titulo;
  final String descricao;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icone, color: cor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(descricao),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
