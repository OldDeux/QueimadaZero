import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/result.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../alertas/presentation/providers/alertas_providers.dart';
import '../../../focos/presentation/providers/mapa_salvo_providers.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../../usuario/presentation/providers/usuario_providers.dart';

/// Configurações do nome (#9), da localização, dos alertas e da privacidade.
///
/// O aviso com o app fechado entra com a issue #22.
class ConfiguracoesPage extends StatelessWidget {
  const ConfiguracoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Secao('Você'),
          _CartaoUsuario(),
          SizedBox(height: 24),
          _Secao('Localização'),
          _CartaoLocalizacao(),
          SizedBox(height: 24),
          _Secao('Alertas'),
          _CartaoAlertas(),
          SizedBox(height: 24),
          _Secao('Sem internet'),
          _CartaoMapaSalvo(),
          SizedBox(height: 24),
          _Secao('Privacidade'),
          Text(
            'Seu nome nunca aparece nos relatos. Com a localização desligada, '
            'o app não usa o GPS, nem com o app fechado.',
            style: TextStyle(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  const _Secao(this.titulo);

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          titulo.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.cinza,
          ),
        ),
      ),
    );
  }
}

/// Nome de quem está usando o app e o botão de sair.
class _CartaoUsuario extends ConsumerWidget {
  const _CartaoUsuario();

  Future<void> _sair(BuildContext context, WidgetRef ref) async {
    // Ao sair, o roteador abre a tela de entrada sozinho.
    final resultado = await ref.read(usuarioProvider.notifier).sair();
    if (resultado case Failed(:final failure) when context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nome = ref.watch(usuarioProvider).value?.nome ?? '';

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        horizontalTitleGap: 12,
        leading: const _Icone(Icons.person_outline),
        title: Text(
          nome,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        subtitle: const Text('Salvo só neste celular'),
        trailing: TextButton(
          onPressed: () => _sair(context, ref),
          child: const Text('Sair'),
        ),
      ),
    );
  }
}

class _CartaoLocalizacao extends ConsumerWidget {
  const _CartaoLocalizacao();

  Future<void> _alternar(
    BuildContext context,
    WidgetRef ref,
    bool ligar,
  ) async {
    if (ligar) {
      // A explicação vem antes do pedido do celular.
      await context.push<bool>(Rotas.permissaoLocalizacao);
      return;
    }
    final resultado = await ref.read(rastreamentoProvider.notifier).desativar();
    if (resultado case Failed(:final failure) when context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rastreamento = ref.watch(rastreamentoProvider);
    final ativado = rastreamento.value ?? false;

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            value: ativado,
            onChanged: rastreamento.isLoading
                ? null
                : (ligar) => _alternar(context, ref, ligar),
            contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            horizontalTitleGap: 12,
            secondary: const _Icone(Icons.location_on_outlined),
            title: const Text(
              'Usar minha localização',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Só para os alertas e para marcar o local do relato',
            ),
          ),
          if (rastreamento.hasError)
            _Situacao(
              icone: Icons.error_outline,
              cor: AppColors.vermelho,
              texto: _mensagem(rastreamento.error),
            )
          else if (ativado)
            const _PosicaoAtual(),
        ],
      ),
    );
  }
}

/// Som e vibração do alerta de proximidade.
class _CartaoAlertas extends ConsumerWidget {
  const _CartaoAlertas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferencias = ref.watch(preferenciasAlertaProvider);
    final notifier = ref.read(preferenciasAlertaProvider.notifier);
    final atuais = preferencias.value;

    Future<void> alterar(
      BuildContext context,
      Future<Result<void>> acao,
    ) async {
      if (await acao case Failed(:final failure) when context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            value: atuais?.som ?? false,
            onChanged: atuais == null
                ? null
                : (som) => alterar(
                    context,
                    notifier.alterar(atuais.copyWith(som: som)),
                  ),
            contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            horizontalTitleGap: 12,
            secondary: const _Icone(Icons.volume_up_outlined),
            title: const Text(
              'Som',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          SwitchListTile(
            value: atuais?.vibracao ?? false,
            onChanged: atuais == null
                ? null
                : (vibracao) => alterar(
                    context,
                    notifier.alterar(atuais.copyWith(vibracao: vibracao)),
                  ),
            contentPadding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            horizontalTitleGap: 12,
            secondary: const _Icone(Icons.vibration),
            title: const Text(
              'Vibração',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          if (preferencias.hasError)
            _Situacao(
              icone: Icons.error_outline,
              cor: AppColors.vermelho,
              texto: _mensagem(preferencias.error),
            ),
        ],
      ),
    );
  }
}

/// Mostra somente os trechos realmente disponíveis no cache local (#85).
class _CartaoMapaSalvo extends ConsumerWidget {
  const _CartaoMapaSalvo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(resumoMapaSalvoProvider);
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            leading: _Icone(Icons.map_outlined),
            title: Text('Mapa offline'),
            subtitle: Text(
              'Só os trechos já visualizados ficam disponíveis sem internet.',
            ),
          ),
          resumo.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: LinearProgressIndicator(),
            ),
            error: (_, _) => const _Situacao(
              icone: Icons.error_outline,
              cor: AppColors.vermelho,
              texto: 'Não foi possível consultar o mapa salvo.',
            ),
            data: (dados) {
              if (dados == null) {
                return const _Situacao(
                  icone: Icons.cloud_off_outlined,
                  cor: AppColors.cinza,
                  texto: 'Armazenamento do mapa indisponível.',
                );
              }
              final horario = dados.ultimoRegistro;
              if (dados.quantidade == 0 || horario == null) {
                return const _Situacao(
                  icone: Icons.map_outlined,
                  cor: AppColors.cinza,
                  texto: 'Nenhum trecho do mapa salvo.',
                  detalhe: 'Abra o mapa com internet para guardar os trechos vistos.',
                );
              }
              return _Situacao(
                icone: Icons.check_circle_outline,
                cor: AppColors.verde,
                texto: 'Trechos do mapa salvos',
                detalhe: 'Último registro: ${Formatacao.dia(horario)}',
              );
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: resumo.isLoading
                  ? null
                  : () => ref.invalidate(resumoMapaSalvoProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Atualizar status'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mostra que o GPS está funcionando, com a precisão da posição.
class _PosicaoAtual extends ConsumerWidget {
  const _PosicaoAtual();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(posicaoProvider)) {
      AsyncData(value: final Posicao posicao) => _Situacao(
        icone: Icons.my_location,
        cor: AppColors.verde,
        texto:
            'Localização ativa · precisão de '
            '${posicao.precisaoMetros.round()} m',
        detalhe:
            '${_grau(posicao.latitude)}, ${_grau(posicao.longitude)} · '
            'atualizada às ${_hora(posicao.horario)}',
      ),
      AsyncError(:final error) => _Situacao(
        icone: Icons.location_off_outlined,
        cor: AppColors.vermelho,
        texto: _mensagem(error),
      ),
      _ => const _Situacao(
        icone: Icons.gps_not_fixed,
        cor: AppColors.cinza,
        texto: 'Procurando o sinal do GPS…',
      ),
    };
  }

  static String _grau(double valor) =>
      valor.toStringAsFixed(5).replaceAll('.', ',');

  static String _hora(DateTime horario) {
    final local = horario.toLocal();
    String doisDigitos(int n) => n.toString().padLeft(2, '0');
    return '${doisDigitos(local.hour)}:${doisDigitos(local.minute)}';
  }
}

String _mensagem(Object? erro) =>
    erro is Failure ? erro.message : const UnexpectedFailure().message;

class _Situacao extends StatelessWidget {
  const _Situacao({
    required this.icone,
    required this.cor,
    required this.texto,
    this.detalhe,
  });

  final IconData icone;
  final Color cor;
  final String texto;
  final String? detalhe;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFD6D3D1))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texto,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detalhe != null)
                  Text(
                    detalhe!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.cinza,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Icone extends StatelessWidget {
  const _Icone(this.icone);

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F1EF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icone, color: AppColors.preto),
    );
  }
}
