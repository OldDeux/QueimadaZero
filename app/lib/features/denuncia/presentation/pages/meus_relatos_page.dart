import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/relato_enviado.dart';
import '../../domain/entities/relato_pendente.dart';
import '../providers/fila_relatos_providers.dart';
import '../providers/historico_envios_providers.dart';

/// Histórico local dos relatos na fila (#29) e dos envios registrados (#28).
/// Os relatos são enviados anonimamente ao Firestore (#26).
class MeusRelatosPage extends ConsumerWidget {
  const MeusRelatosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estadoFila = ref.watch(filaRelatosProvider);
    final estadoHistorico = ref.watch(historicoEnviosProvider);
    final enviados = estadoHistorico.value ?? const <RelatoEnviado>[];
    final idsEnviados = enviados.map((relato) => relato.id).toSet();
    // Se a remoção de um relato da fila falhar, não exiba os dois status.
    final fila = (estadoFila.value ?? const <RelatoPendente>[])
        .where((relato) => !idsEnviados.contains(relato.id))
        .toList();
    final vazio =
        !estadoFila.isLoading &&
        !estadoFila.hasError &&
        !estadoHistorico.isLoading &&
        !estadoHistorico.hasError &&
        fila.isEmpty &&
        enviados.isEmpty;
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
            if (estadoFila.isLoading && fila.isEmpty)
              const _CarregandoLeitura(mensagem: 'Carregando a fila...'),
            if (estadoFila.hasError)
              _FalhaLeitura(
                mensagem: 'Não foi possível ler os relatos na fila.',
                onRetry: () => ref.invalidate(filaRelatosProvider),
              ),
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
            ],
            if (estadoHistorico.isLoading && enviados.isEmpty)
              const _CarregandoLeitura(mensagem: 'Carregando o histórico...'),
            if (estadoHistorico.hasError)
              _FalhaLeitura(
                mensagem: 'Não foi possível ler o histórico de envios.',
                onRetry: () => ref.invalidate(historicoEnviosProvider),
              ),
            if (enviados.isNotEmpty) ...[
              Semantics(
                header: true,
                child: Text(
                  'Relatos enviados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 4),
              const Text('Registros de envio guardados neste dispositivo.'),
              for (final relato in enviados) _RelatoEnviado(relato: relato),
              const SizedBox(height: 24),
            ],
            if (vazio)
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
                        'Seus relatos na fila e os envios registrados aparecerão aqui.',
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
              descricao: 'O envio do relato foi registrado no dispositivo.',
              cor: AppColors.verde,
            ),
            const _StatusRelato(
              icone: Icons.schedule_outlined,
              titulo: 'Na fila',
              descricao: 'O relato aguarda envio ao servidor.',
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

class _RelatoEnviado extends StatelessWidget {
  const _RelatoEnviado({required this.relato});

  final RelatoEnviado relato;

  @override
  Widget build(BuildContext context) {
    final id = relato.id.valor;
    final resumo = id.length > 12 ? '${id.substring(0, 12)}…' : id;
    return Card(
      key: ValueKey('enviado-$id'),
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: const Icon(
          Icons.check_circle_outline,
          color: AppColors.verde,
          size: 28,
        ),
        title: const Text(
          'Enviado',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enviado ${Formatacao.dia(relato.enviadoEm).toLowerCase()}'),
            Tooltip(message: id, child: Text('ID: $resumo')),
          ],
        ),
      ),
    );
  }
}

class _CarregandoLeitura extends StatelessWidget {
  const _CarregandoLeitura({required this.mensagem});

  final String mensagem;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      children: [
        const LinearProgressIndicator(),
        const SizedBox(height: 8),
        Text(mensagem),
      ],
    ),
  );
}

class _FalhaLeitura extends StatelessWidget {
  const _FalhaLeitura({required this.mensagem, required this.onRetry});

  final String mensagem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(mensagem),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    ),
  );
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
