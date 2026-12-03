import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/qualidade_ar.dart';
import '../providers/qualidade_ar_providers.dart';
import 'cores_do_ceu.dart';

/// Card da Home com a qualidade do ar onde a pessoa está (issue #10).
///
/// Segue o card do topo da tela inicial do protótipo: rótulo em cinza, ícone
/// na cor do nível, nome do nível, índice à direita, escala com 5 faixas e o
/// horário da atualização.
///
/// Estados:
/// * carregando a primeira vez;
/// * dado atual, com o horário da medição;
/// * dado salvo: a atualização falhou, então mostra o último dado recebido
///   com o horário dele;
/// * erro amigável, com "Tentar novamente", quando ainda não há dado salvo.
class CardQualidadeAr extends ConsumerWidget {
  const CardQualidadeAr({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(qualidadeArAtualProvider);
    final cidade = ref.watch(localQualidadeArProvider).nome;
    void atualizar() => ref.invalidate(qualidadeArAtualProvider);

    // Com dado (atual ou salvo), o card continua visível mesmo se a
    // atualização falhar.
    final Widget conteudo;
    if (estado.hasValue) {
      conteudo = _ComDado(
        qualidade: estado.requireValue,
        falhaAoAtualizar: estado.hasError ? estado.error : null,
      );
    } else if (estado.hasError) {
      conteudo = _Erro(erro: estado.error!, onTentarNovamente: atualizar);
    } else {
      conteudo = const _Carregando();
    }

    return _Moldura(
      cidade: cidade,
      atualizando: estado.isLoading,
      onAtualizar: estado.hasValue ? atualizar : null,
      child: conteudo,
    );
  }
}

/// Fundo branco com sombra e a linha de cima, iguais em todos os estados,
/// para o card não mudar de altura.
class _Moldura extends StatelessWidget {
  const _Moldura({
    required this.cidade,
    required this.atualizando,
    required this.onAtualizar,
    required this.child,
  });

  final String cidade;
  final bool atualizando;
  final VoidCallback? onAtualizar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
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
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'QUALIDADE DO AR · $cidade'.toUpperCase(),
                    style: textos.labelMedium?.copyWith(
                      color: AppColors.cinza,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                if (atualizando)
                  const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (onAtualizar != null)
                  IconButton(
                    tooltip: 'Atualizar qualidade do ar',
                    icon: const Icon(Icons.refresh),
                    onPressed: onAtualizar,
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
            Padding(padding: const EdgeInsets.only(right: 12), child: child),
          ],
        ),
      ),
    );
  }
}

class _ComDado extends StatelessWidget {
  const _ComDado({required this.qualidade, required this.falhaAoAtualizar});

  final QualidadeAr qualidade;
  final Object? falhaAoAtualizar;

  @override
  Widget build(BuildContext context) {
    final nivel = qualidade.nivel;
    final textos = Theme.of(context).textTheme;
    final hora = _hora(qualidade.atualizadoEm);
    // Dado salvo: veio do celular (a API falhou) ou é o último valor que
    // ficou na tela quando a atualização falhou.
    final salvo = qualidade.doCache || falhaAoAtualizar != null;
    final rodape = !salvo
        ? 'Atualizado às $hora · Fonte: Open-Meteo (CAMS)'
        : falhaAoAtualizar is NetworkFailure
        ? 'Sem conexão. Mostrando o dado das $hora.'
        : 'Não deu para atualizar. Mostrando o dado das $hora.';

    return Semantics(
      container: true,
      label:
          'Qualidade do ar ${nivel.rotulo}, índice ${qualidade.indice}. '
          '${nivel.orientacao}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: nivel.cor,
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.air, size: 22, color: nivel.corIcone),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  nivel.rotulo,
                  style: textos.headlineSmall?.copyWith(color: nivel.corTexto),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Índice AQI',
                    style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                  ),
                  Text('${qualidade.indice}', style: textos.headlineSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Escala(nivel: nivel),
          const SizedBox(height: 8),
          Row(
            children: [
              if (salvo) ...[
                const Icon(Icons.history, size: 16, color: AppColors.cinza),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  rodape,
                  style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Barra com as 5 faixas da escala e um marcador na faixa atual.
class _Escala extends StatelessWidget {
  const _Escala({required this.nivel});

  final NivelQualidadeAr nivel;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 14,
        child: Row(
          children: [
            for (final faixa in NivelQualidadeAr.values) ...[
              Expanded(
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
              if (faixa != NivelQualidadeAr.values.last)
                const SizedBox(width: 4),
            ],
          ],
        ),
      ),
    );
  }
}

class _Carregando extends StatelessWidget {
  const _Carregando();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          SizedBox(width: 12),
          Expanded(child: Text('Carregando a qualidade do ar...')),
        ],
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

    // O botão fica embaixo do texto para caber em celular estreito.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              offline ? Icons.wifi_off : Icons.cloud_off,
              color: AppColors.cinza,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offline
                        ? 'Você está offline'
                        : 'Qualidade do ar indisponível',
                    style: textos.titleMedium,
                  ),
                  Text(
                    mensagem,
                    style: textos.bodySmall?.copyWith(color: AppColors.cinza),
                  ),
                ],
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: onTentarNovamente,
          child: const Text('Tentar novamente'),
        ),
      ],
    );
  }
}

/// Hora local no formato 14:32.
String _hora(DateTime data) {
  final local = data.toLocal();
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(local.hour)}:${dois(local.minute)}';
}
