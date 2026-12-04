import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/formatacao.dart';
import '../../../../core/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/entities/status_relato.dart';
import '../providers/fila_relatos_providers.dart';
import '../providers/historico_envios_providers.dart';

/// Detalhes e andamento do relato, usando apenas os dados locais (#83).
class DetalheRelatoPage extends ConsumerStatefulWidget {
  const DetalheRelatoPage({
    super.key,
    required this.id,
    this.pendenteInicial,
    this.enviadoInicial,
  }) : assert((pendenteInicial == null) != (enviadoInicial == null));

  final IdentificadorRelato id;
  final RelatoPendente? pendenteInicial;
  final RelatoComStatus? enviadoInicial;

  @override
  ConsumerState<DetalheRelatoPage> createState() => _DetalheRelatoPageState();
}

class _DetalheRelatoPageState extends ConsumerState<DetalheRelatoPage> {
  bool _excluindo = false;

  static String _dataHora(DateTime data) {
    final local = data.toLocal();
    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');
    return '$dia/$mes/${local.year} às ${Formatacao.hora(local)}';
  }

  Future<void> _excluir() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir este relato?'),
        content: const Text(
          'O relato será retirado deste dispositivo e da fila, se ainda '
          'estiver aguardando envio. Se já tiver sido transmitido, '
          'continuará no servidor. Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.vermelho),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir deste dispositivo'),
          ),
        ],
      ),
    );
    if (!mounted || confirmado != true) return;
    setState(() => _excluindo = true);
    final resultado = await ref
        .read(enviadorFilaProvider.notifier)
        .excluirLocalmente(widget.id);
    if (!mounted) return;
    setState(() => _excluindo = false);
    switch (resultado) {
      case Success():
        if (ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      case Failed(:final failure):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enviados = ref.watch(relatosComStatusProvider).value ?? const [];
    final fila = ref.watch(filaRelatosProvider).value ?? const [];
    // Se o envio terminar enquanto esta tela está aberta, atualiza o status.
    final enviado =
        enviados.where((item) => item.relato.id == widget.id).firstOrNull ??
        widget.enviadoInicial;
    final pendente = enviado == null
        ? fila.where((item) => item.id == widget.id).firstOrNull ??
              widget.pendenteInicial
        : null;
    final detalhes = enviado?.relato.detalhes;
    final status = enviado?.status;
    final relatadoEm = detalhes?.relatadoEm ?? pendente?.criadoEm;
    final enviadoEm = enviado?.relato.enviadoEm;
    final dataProtocolo = relatadoEm ?? enviadoEm;
    final latitude = detalhes?.latitude ?? pendente?.latitude;
    final longitude = detalhes?.longitude ?? pendente?.longitude;
    final descricao = detalhes?.descricao ?? pendente?.descricao;
    final (rotulo, icone, cor) = switch (status) {
      null => ('Na fila', Icons.schedule, AppColors.laranjaEscuro),
      StatusRelato.enviado => (
        'Enviado',
        Icons.cloud_done_outlined,
        AppColors.preto,
      ),
      StatusRelato.confirmado => (
        'Confirmado',
        Icons.check_circle_outline,
        AppColors.verde,
      ),
      StatusRelato.naoConfirmado => (
        'Não confirmado',
        Icons.info_outline,
        AppColors.cinza,
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do relato')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icone, color: cor, size: 28),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rotulo,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(color: cor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Protocolo'),
                    SelectableText(
                      dataProtocolo == null
                          ? widget.id.valor
                          : widget.id.protocolo(dataProtocolo),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      relatadoEm == null ? 'Data do envio' : 'Data do relato',
                    ),
                    Text(
                      dataProtocolo == null
                          ? 'Não armazenada'
                          : _dataHora(dataProtocolo),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Informações do relato',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Local registrado'),
                    subtitle: Text(
                      latitude == null || longitude == null
                          ? 'Localização não armazenada'
                          : 'Latitude: ${latitude.toStringAsFixed(5)}\nLongitude: ${longitude.toStringAsFixed(5)}',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notes),
                    title: const Text('Descrição'),
                    subtitle: Text(
                      descricao ??
                          (detalhes == null && pendente == null
                              ? 'Descrição não armazenada'
                              : 'Sem descrição'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Andamento do relato',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.verde,
                    ),
                    title: const Text('Registro local'),
                    subtitle: Text(
                      relatadoEm == null
                          ? 'Horário original não armazenado'
                          : _dataHora(relatadoEm),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      enviadoEm == null
                          ? Icons.schedule
                          : Icons.check_circle_outline,
                      color: enviadoEm == null
                          ? AppColors.laranjaEscuro
                          : AppColors.verde,
                    ),
                    title: Text(
                      enviadoEm == null ? 'Aguardando envio' : 'Enviado',
                    ),
                    subtitle: Text(
                      enviadoEm == null
                          ? 'Guardado na fila deste dispositivo.'
                          : _dataHora(enviadoEm),
                    ),
                  ),
                  if (enviadoEm != null) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(icone, color: cor),
                      title: Text(switch (status) {
                        StatusRelato.confirmado => 'Confirmado',
                        StatusRelato.naoConfirmado => 'Não confirmado',
                        _ => 'Aguardando confirmação',
                      }),
                      subtitle: Text(switch (status) {
                        StatusRelato.confirmado =>
                          detalhes?.confirmadoEm == null
                              ? 'Correspondência com foco ou outros relatos.'
                              : _dataHora(detalhes!.confirmadoEm!),
                        StatusRelato.naoConfirmado =>
                          'Sem confirmação registrada na janela de 24 horas.',
                        _ => 'A confirmação depende dos focos e relatos da região.',
                      }),
                    ),
                  ],
                ],
              ),
            ),
            if (detalhes == null && pendente == null)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  'Os registros antigos podem não ter localização, descrição ou horário original.',
                ),
              ),
            const SizedBox(height: 24),
            const Text(
              'A exclusão é apenas local. Um relato já transmitido permanece no servidor.',
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.vermelho,
              ),
              onPressed: _excluindo ? null : _excluir,
              icon: const Icon(Icons.delete_outline),
              label: Text(_excluindo ? 'Excluindo...' : 'Excluir relato'),
            ),
          ],
        ),
      ),
    );
  }
}
