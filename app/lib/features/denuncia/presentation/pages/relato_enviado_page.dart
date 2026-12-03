import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/formatacao.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/identificador_relato.dart';
import '../providers/fila_relatos_providers.dart';

/// Confirmação depois de tocar em "Enviar relato" (#81), como a tela 11 do
/// protótipo.
///
/// O relato sempre passa pela fila (#29), então a tela acompanha o envio e
/// muda sozinha:
/// * **enviando:** logo depois do toque, enquanto a fila tenta enviar;
/// * **enviado:** o relato saiu da fila e já está no servidor;
/// * **guardado:** continua na fila, esperando internet.
///
/// A tela substitui o formulário na pilha, então o voltar do celular leva
/// ao mapa, e não de volta ao formulário.
class RelatoEnviadoPage extends ConsumerWidget {
  const RelatoEnviadoPage({
    super.key,
    required this.id,
    required this.relatadoEm,
  });

  final IdentificadorRelato id;
  final DateTime relatadoEm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final naFila =
        ref.watch(filaRelatosProvider).value?.any((r) => r.id == id) ?? true;
    final enviando = ref.watch(enviadorFilaProvider);
    final situacao = !naFila
        ? _Situacao.enviado
        : enviando
        ? _Situacao.enviando
        : _Situacao.guardado;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, limites) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: limites.maxHeight - 40),
              // Os botões ficam no rodapé, como no protótipo. Em tela baixa,
              // tudo rola junto.
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _Icone(situacao: situacao),
                    const SizedBox(height: 24),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        situacao.rotulo,
                        textAlign: TextAlign.center,
                        style: textos.labelLarge?.copyWith(
                          color: situacao.cor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      header: true,
                      child: Text(
                        'Obrigado por avisar!',
                        textAlign: TextAlign.center,
                        style: textos.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      situacao.explicacao,
                      textAlign: TextAlign.center,
                      style: textos.bodyLarge?.copyWith(color: AppColors.cinza),
                    ),
                    const SizedBox(height: 24),
                    _Protocolo(
                      protocolo: id.protocolo(relatadoEm),
                      relatadoEm: relatadoEm,
                    ),
                    const SizedBox(height: 32),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => context.go(Rotas.relatos),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.preto,
                        foregroundColor: AppColors.branco,
                      ),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('Acompanhar relato'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(Rotas.mapa),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.laranjaEscuro,
                        minimumSize: const Size.fromHeight(48),
                        textStyle: textos.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Voltar ao mapa'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Situacao {
  enviando(
    'ENVIANDO RELATO',
    'Estamos enviando seu relato. Assim que chegar, ele aparece no mapa para '
        'quem está perto.',
    AppColors.cinza,
  ),
  enviado(
    'RELATO ENVIADO',
    'Seu relato já aparece no mapa para quem está perto. Ele vai ser '
        'confirmado se bater com os dados do INPE ou com outros relatos da '
        'região.',
    AppColors.verde,
  ),
  guardado(
    'RELATO GUARDADO',
    'Seu relato ficou guardado neste celular e vai ser enviado sozinho '
        'assim que houver internet. Você acompanha em "Meus relatos".',
    AppColors.laranjaEscuro,
  );

  const _Situacao(this.rotulo, this.explicacao, this.cor);

  final String rotulo;
  final String explicacao;
  final Color cor;
}

/// Círculo do topo: check verde quando enviou, nuvem laranja quando ficou na
/// fila e carregando enquanto envia.
class _Icone extends StatelessWidget {
  const _Icone({required this.situacao});

  final _Situacao situacao;

  @override
  Widget build(BuildContext context) {
    final cor = situacao.cor;
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            color: cor.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: switch (situacao) {
              _Situacao.enviando => const SizedBox.square(
                dimension: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.branco,
                ),
              ),
              _Situacao.enviado => const Icon(
                Icons.check,
                size: 40,
                color: AppColors.branco,
              ),
              _Situacao.guardado => const Icon(
                Icons.cloud_upload_outlined,
                size: 36,
                color: AppColors.branco,
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// Quadro cinza com o protocolo e a hora do relato.
class _Protocolo extends StatelessWidget {
  const _Protocolo({required this.protocolo, required this.relatadoEm});

  final String protocolo;
  final DateTime relatadoEm;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F1EF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Column(
          children: [
            Text(
              'PROTOCOLO',
              style: textos.labelMedium?.copyWith(
                color: AppColors.cinza,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            SelectableText(
              protocolo,
              textAlign: TextAlign.center,
              style: textos.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Relatado ${Formatacao.dia(relatadoEm).toLowerCase()}',
              style: textos.bodyMedium?.copyWith(color: AppColors.cinza),
            ),
          ],
        ),
      ),
    );
  }
}
