import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/entities/status_relato.dart';
import '../providers/fila_relatos_providers.dart';
import '../providers/historico_envios_providers.dart';
import 'detalhe_relato_page.dart';

/// Histórico local dos relatos na fila (#29) e dos envios registrados (#28).
/// Os relatos são enviados anonimamente ao Firestore (#26).
///
/// Os enviados têm filtros e o status de cada um, como a tela 12 do
/// protótipo (#82): Enviado, Confirmado ou Não confirmado.
class MeusRelatosPage extends ConsumerStatefulWidget {
  const MeusRelatosPage({super.key});

  @override
  ConsumerState<MeusRelatosPage> createState() => _MeusRelatosPageState();
}

/// Filtros da lista de enviados. `null` mostra todos.
const _filtros = <StatusRelato?>[
  null,
  StatusRelato.enviado,
  StatusRelato.confirmado,
  StatusRelato.naoConfirmado,
];

class _MeusRelatosPageState extends ConsumerState<MeusRelatosPage> {
  StatusRelato? _filtro;

  @override
  Widget build(BuildContext context) {
    final estadoFila = ref.watch(filaRelatosProvider);
    final estadoHistorico = ref.watch(relatosComStatusProvider);
    final enviados = estadoHistorico.value ?? const <RelatoComStatus>[];
    final idsEnviados = enviados.map((item) => item.relato.id).toSet();
    // Se a remoção de um relato da fila falhar, não exiba os dois status.
    final fila = (estadoFila.value ?? const <RelatoPendente>[])
        .where((relato) => !idsEnviados.contains(relato.id))
        .toList();
    final filtrados = [
      for (final item in enviados)
        if (_filtro == null || item.status == _filtro) item,
    ];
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
              const SizedBox(height: 8),
              _Filtros(
                selecionado: _filtro,
                total: enviados.length,
                onSelecionar: (filtro) => setState(() => _filtro = filtro),
              ),
              for (final item in filtrados) _RelatoEnviado(item: item),
              if (filtrados.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Nenhum relato com esse status.',
                    textAlign: TextAlign.center,
                  ),
                ),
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
            const SizedBox(height: 8),
            const _ComoFuncionaConfirmacao(),
            const SizedBox(height: 16),
            Text(
              'Seus relatos ficam salvos neste celular.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.cinza),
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
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                DetalheRelatoPage(id: relato.id, pendenteInicial: relato),
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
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
            Flexible(
              child: Text(
                'Na fila',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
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

/// Card de um relato enviado, como na tela 12 do protótipo.
class _RelatoEnviado extends StatelessWidget {
  const _RelatoEnviado({required this.item});

  final RelatoComStatus item;

  @override
  Widget build(BuildContext context) {
    final relato = item.relato;
    final textos = Theme.of(context).textTheme;
    final descricao = relato.detalhes?.descricao;
    return Card(
      key: ValueKey('enviado-${relato.id.valor}'),
      margin: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                DetalheRelatoPage(id: relato.id, enviadoInicial: item),
          ),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // A foto não fica guardada depois do envio (#82).
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F1EF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.image_outlined, color: AppColors.cinza),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      descricao ?? 'Relato de fumaça',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textos.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatacao.dia(relato.relatadoEm)} · ${relato.protocolo}',
                      style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                    ),
                    const SizedBox(height: 6),
                    _SeloStatus(status: item.status),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Selo do status: relógio para enviado, check verde para confirmado e X
/// para não confirmado.
class _SeloStatus extends StatelessWidget {
  const _SeloStatus({required this.status});

  final StatusRelato status;

  @override
  Widget build(BuildContext context) {
    final (icone, cor, fundo) = switch (status) {
      StatusRelato.enviado => (
        Icons.schedule,
        AppColors.preto,
        const Color(0xFFF3F1EF),
      ),
      StatusRelato.confirmado => (
        Icons.check,
        AppColors.verde,
        const Color(0xFFE3F1EA),
      ),
      StatusRelato.naoConfirmado => (
        Icons.close,
        AppColors.cinza,
        const Color(0xFFF3F1EF),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 16, color: cor),
            const SizedBox(width: 4),
            Text(
              status.rotulo,
              style: TextStyle(
                color: cor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Todos (n), Enviados, Confirmados e Não confirmados.
class _Filtros extends StatelessWidget {
  const _Filtros({
    required this.selecionado,
    required this.total,
    required this.onSelecionar,
  });

  final StatusRelato? selecionado;
  final int total;
  final ValueChanged<StatusRelato?> onSelecionar;

  static String _nome(StatusRelato? filtro, int total) => switch (filtro) {
    null => 'Todos ($total)',
    StatusRelato.enviado => 'Enviados',
    StatusRelato.confirmado => 'Confirmados',
    StatusRelato.naoConfirmado => 'Não confirmados',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filtro in _filtros)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(_nome(filtro, total)),
                selected: filtro == selecionado,
                showCheckmark: false,
                selectedColor: AppColors.preto,
                backgroundColor: AppColors.branco,
                labelStyle: TextStyle(
                  color: filtro == selecionado
                      ? AppColors.branco
                      : AppColors.preto,
                  fontWeight: FontWeight.w700,
                ),
                shape: const StadiumBorder(
                  side: BorderSide(color: Color(0xFFE7E5E4)),
                ),
                onSelected: (_) => onSelecionar(filtro),
              ),
            ),
        ],
      ),
    );
  }
}

/// Quadro laranja claro que explica os status.
class _ComoFuncionaConfirmacao extends StatelessWidget {
  const _ComoFuncionaConfirmacao();

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9DF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: AppColors.laranjaEscuro),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Como funciona a confirmação',
                      style: textos.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Na fila: esperando internet para sair do celular.\n'
                    'Enviado: chegou, mas ainda não bateu com nada.\n'
                    'Confirmado: bateu com um foco do INPE ou com outros '
                    'relatos perto do mesmo lugar.\n'
                    'Não confirmado: em 24 horas, não apareceu nenhum dado '
                    'ou relato parecido.',
                  ),
                ],
              ),
            ),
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
