import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/qualidade_ar.dart';
import '../providers/qualidade_ar_providers.dart';
import '../widgets/cores_do_ceu.dart';
import '../widgets/escala_qualidade_ar.dart';

/// Aba "Qualidade do ar" (#17), como a tela do protótipo: índice grande, nível,
/// escala, o que fazer agora e o atalho para as orientações.
///
/// Usa o mesmo provider do card da Home, que se atualiza sozinho a cada 5
/// minutos. Puxar a tela para baixo também atualiza.
class QualidadeArPage extends ConsumerWidget {
  const QualidadeArPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(qualidadeArAtualProvider);
    final local = ref.watch(localQualidadeArProvider).nome;

    Future<void> atualizar() async {
      try {
        ref.invalidate(qualidadeArAtualProvider);
        await ref.read(qualidadeArAtualProvider.future);
      } catch (_) {
        // O erro aparece na própria tela.
      }
    }

    final Widget corpo;
    if (estado.hasValue) {
      corpo = RefreshIndicator(
        onRefresh: atualizar,
        child: _Conteudo(
          local: local,
          qualidade: estado.requireValue,
          falhaAoAtualizar: estado.hasError ? estado.error : null,
        ),
      );
    } else if (estado.hasError) {
      corpo = _Erro(
        erro: estado.error!,
        onTentarNovamente: () => ref.invalidate(qualidadeArAtualProvider),
      );
    } else {
      corpo = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qualidade do ar'),
        actions: const [AcoesTopo()],
      ),
      body: corpo,
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.local,
    required this.qualidade,
    required this.falhaAoAtualizar,
  });

  final String local;
  final QualidadeAr qualidade;
  final Object? falhaAoAtualizar;

  @override
  Widget build(BuildContext context) {
    return ListView(
      // Deixa puxar para atualizar mesmo quando tudo cabe na tela.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Center(child: _Local(nome: local)),
        const SizedBox(height: 12),
        _CardIndice(qualidade: qualidade, falhaAoAtualizar: falhaAoAtualizar),
        const SizedBox(height: 16),
        _OQueFazer(nivel: qualidade.nivel),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.go(Rotas.dicas),
          icon: const Icon(Icons.shield_outlined),
          label: const Text('Ver orientações de proteção'),
        ),
        const SizedBox(height: 16),
        Text(
          'Índice US AQI da Open-Meteo (CAMS), mostrado nos 5 níveis do '
          'Índice de Qualidade do Ar (IQAr) usado no Brasil. Atualiza sozinho '
          'a cada 5 minutos.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.cinza),
        ),
      ],
    );
  }
}

/// Onde o índice foi medido: "Perto de você" com o GPS, ou a cidade padrão.
class _Local extends StatelessWidget {
  const _Local({required this.nome});

  final String nome;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.branco,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFE7E5E4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: AppColors.laranjaEscuro,
            ),
            const SizedBox(width: 6),
            Text(
              nome,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardIndice extends StatelessWidget {
  const _CardIndice({required this.qualidade, required this.falhaAoAtualizar});

  final QualidadeAr qualidade;
  final Object? falhaAoAtualizar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final nivel = qualidade.nivel;
    final hora = Formatacao.hora(qualidade.atualizadoEm);
    final pm25 = qualidade.pm25.toStringAsFixed(1).replaceAll('.', ',');
    final salvo = qualidade.doCache || falhaAoAtualizar != null;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.branco,
        borderRadius: BorderRadius.all(Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F15383F),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          children: [
            Text(
              'ÍNDICE AGORA · $hora',
              style: textos.labelMedium?.copyWith(
                color: AppColors.cinza,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Semantics(
              label: 'Índice ${qualidade.indice}, qualidade ${nivel.rotulo}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(
                    '${qualidade.indice}',
                    style: textos.displayMedium?.copyWith(
                      color: AppColors.preto,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'AQI',
                    style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                  ),
                  const SizedBox(height: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: nivel.cor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Text(
                        nivel.rotulo,
                        style: textos.labelLarge?.copyWith(
                          color: nivel.corTexto,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            EscalaQualidadeAr(nivel: nivel, mostrarNomes: true),
            const SizedBox(height: 14),
            Text(
              nivel.orientacao,
              textAlign: TextAlign.center,
              style: textos.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Partículas finas (MP2.5): $pm25 µg/m³',
              textAlign: TextAlign.center,
              style: textos.bodySmall?.copyWith(color: AppColors.cinza),
            ),
            if (salvo) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 16, color: AppColors.cinza),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      qualidade.atualizando
                          ? 'Atualizando. Mostrando o dado das $hora.'
                          : falhaAoAtualizar is NetworkFailure
                          ? 'Sem conexão. Mostrando o dado das $hora.'
                          : 'Não deu para atualizar. Mostrando o dado das $hora.',
                      style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Card preto com os 3 cuidados do nível atual.
class _OQueFazer extends StatelessWidget {
  const _OQueFazer({required this.nivel});

  final NivelQualidadeAr nivel;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.preto,
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.laranja,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.shield_outlined,
                      color: AppColors.branco,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'O que fazer agora',
                          style: textos.titleMedium?.copyWith(
                            color: AppColors.branco,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        'Principalmente se você tem asma ou bronquite',
                        style: textos.bodySmall?.copyWith(
                          color: const Color(0xFFD6D3D1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final cuidado in nivel.cuidados)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check, color: AppColors.laranja, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cuidado,
                        style: textos.bodyLarge?.copyWith(
                          color: AppColors.branco,
                        ),
                      ),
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

class _Erro extends StatelessWidget {
  const _Erro({required this.erro, required this.onTentarNovamente});

  final Object erro;
  final VoidCallback onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final offline = erro is NetworkFailure;
    final mensagem = erro is Failure
        ? (erro as Failure).message
        : const UnexpectedFailure().message;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              offline ? Icons.wifi_off : Icons.cloud_off,
              size: 48,
              color: AppColors.cinza,
            ),
            const SizedBox(height: 12),
            Text(
              offline ? 'Você está offline' : 'Qualidade do ar indisponível',
              textAlign: TextAlign.center,
              style: textos.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: textos.bodyMedium?.copyWith(color: AppColors.cinza),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onTentarNovamente,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
