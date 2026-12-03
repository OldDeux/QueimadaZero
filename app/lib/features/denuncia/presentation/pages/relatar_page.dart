import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../localizacao/domain/entities/posicao.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../domain/entities/foto.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/origem_foto.dart';
import '../../domain/usecases/fila_relatos.dart';
import '../providers/denuncia_providers.dart';
import '../providers/fila_relatos_providers.dart';

/// Fluxo de relato: foto, localização confirmada e descrição opcional.
///
/// "Enviar" guarda o relato na fila (#29), que envia na hora se houver
/// conexão ou assim que ela voltar.
class RelatarPage extends ConsumerStatefulWidget {
  const RelatarPage({super.key});

  @override
  ConsumerState<RelatarPage> createState() => _RelatarPageState();
}

class _RelatarPageState extends ConsumerState<RelatarPage> {
  Foto? _foto;
  Posicao? _posicaoConfirmada;
  bool _ocupado = false;
  String? _erroFoto;
  bool _enviando = false;
  String? _erroEnvio;
  final _descricao = TextEditingController();

  @override
  void dispose() {
    _descricao.dispose();
    super.dispose();
  }

  // Não usa valores antigos que o Riverpod mantém durante uma falha ou recarga.
  T? _valorAtual<T>(AsyncValue<T> estado) =>
      estado.isLoading || estado.hasError ? null : estado.asData?.value;

  Posicao? _posicaoDisponivel() {
    if (_valorAtual(ref.read(rastreamentoProvider)) != true) return null;
    return _valorAtual<Posicao?>(ref.read(posicaoProvider));
  }

  void _limparConfirmacao() {
    if (_posicaoConfirmada != null) {
      setState(() => _posicaoConfirmada = null);
    }
  }

  void _confirmarLocalizacao(Posicao exibida) {
    if (_enviando || _posicaoDisponivel() == null) return;
    // Guarda a posição exibida, não a próxima leitura do GPS.
    setState(() => _posicaoConfirmada = exibida);
  }

  void _atualizarLocalizacao() {
    if (_enviando) return;
    _limparConfirmacao();
    if (_valorAtual(ref.read(rastreamentoProvider)) == true) {
      ref.invalidate(posicaoProvider);
    }
  }

  Future<void> _ativarLocalizacao() async {
    if (_enviando) return;
    final ativada = await context.push<bool>(Rotas.permissaoLocalizacao);
    if (mounted && ativada == true) _atualizarLocalizacao();
  }

  Future<void> _enviar() async {
    final foto = _foto;
    final posicao = _posicaoConfirmada;
    if (foto == null ||
        posicao == null ||
        _posicaoDisponivel() == null ||
        _ocupado ||
        _enviando) {
      return;
    }
    setState(() {
      _enviando = true;
      _erroEnvio = null;
    });

    final resultado = await ref.read(enfileirarRelatoProvider)(
      NovoRelato(
        foto: foto,
        latitude: posicao.latitude,
        longitude: posicao.longitude,
        descricao: _descricao.text,
      ),
    );
    if (!mounted) return;
    final String? aviso;
    switch (resultado) {
      case Failed(:final failure):
        setState(() {
          _enviando = false;
          _erroEnvio = failure.message;
        });
        return;
      case Success(value: ResultadoEnfileirar.jaEnviado):
        aviso = 'Este relato já tinha sido enviado.';
      case Success(value: ResultadoEnfileirar.jaNaFila):
        aviso = 'Este relato já está na fila de envio.';
      case Success(value: ResultadoEnfileirar.naFila):
        // Relato novo: a tela de confirmação (#81) acompanha o envio.
        aviso = null;
    }
    ref.invalidate(filaRelatosProvider);
    unawaited(ref.read(enviadorFilaProvider.notifier).enviarAgora());
    if (aviso == null) {
      // Substitui o formulário: o voltar da confirmação cai no mapa.
      context.pushReplacement(
        Rotas.relatoEnviadoDe(
          IdentificadorRelato.daFoto(foto).valor,
          DateTime.now(),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(aviso)));
    context.go(Rotas.relatos);
  }

  Future<void> _capturar(OrigemFoto origem) async {
    if (_ocupado || _enviando) return;
    setState(() {
      _ocupado = true;
      _erroFoto = null;
    });

    final resultado = await ref.read(capturarFotoProvider)(origem);
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      switch (resultado) {
        case Success(:final value?):
          _foto = value;
        case Success():
          break; // A pessoa cancelou: mantém a foto que já havia.
        case Failed(:final failure):
          _erroFoto = failure.message;
      }
    });
  }

  void _removerFoto() {
    if (_enviando) return;
    setState(() {
      _foto = null;
      _erroFoto = null;
    });
  }

  Widget _conteudoLocalizacao(
    AsyncValue<bool> rastreamento,
    AsyncValue<Posicao?> estadoPosicao,
  ) {
    if (rastreamento.isLoading) {
      return const Text('Verificando permissão de localização...');
    }
    if (rastreamento.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Não foi possível verificar a localização.'),
          OutlinedButton(
            onPressed: _enviando
                ? null
                : () => ref.invalidate(rastreamentoProvider),
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }
    if (_valorAtual(rastreamento) != true) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Localização desligada',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'O relato precisa da sua localização para chegar a quem está perto.',
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _enviando ? null : _ativarLocalizacao,
            child: const Text('Ativar localização'),
          ),
        ],
      );
    }
    if (estadoPosicao.hasError && !estadoPosicao.isLoading) {
      final erro = estadoPosicao.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Não foi possível obter a localização.',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          if (erro is Failure) Text(erro.message),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _enviando ? null : _atualizarLocalizacao,
            child: const Text('Tentar novamente'),
          ),
          TextButton(
            onPressed: _enviando ? null : _ativarLocalizacao,
            child: const Text('Verificar permissão e GPS'),
          ),
        ],
      );
    }
    final atual = _valorAtual(estadoPosicao);
    if (atual == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Buscando localização...'),
          const SizedBox(height: 6),
          const Text('Aguarde o GPS obter a posição do celular.'),
          OutlinedButton(
            onPressed: _enviando ? null : _atualizarLocalizacao,
            child: const Text('Tentar novamente'),
          ),
        ],
      );
    }

    final confirmada = _posicaoConfirmada != null;
    final exibida = _posicaoConfirmada ?? atual;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(confirmada ? Icons.check_circle_outline : Icons.my_location),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                confirmada ? 'Localização confirmada' : 'Sua localização atual',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Latitude: ${exibida.latitude.toStringAsFixed(6)}'),
        Text('Longitude: ${exibida.longitude.toStringAsFixed(6)}'),
        Text('Precisão de cerca de ${exibida.precisaoMetros.round()} m.'),
        const SizedBox(height: 8),
        Text(
          confirmada
              ? 'O relato usará esta posição, mesmo se você se deslocar.'
              : 'Confira a posição antes de confirmar.',
        ),
        if (!confirmada) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _enviando ? null : () => _confirmarLocalizacao(exibida),
            icon: const Icon(Icons.check),
            label: const Text('Confirmar localização'),
          ),
        ],
        OutlinedButton.icon(
          onPressed: _enviando ? null : _atualizarLocalizacao,
          icon: const Icon(Icons.refresh),
          label: const Text('Atualizar localização'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final rastreamento = ref.watch(rastreamentoProvider);
    final estadoPosicao = ref.watch(posicaoProvider);
    ref.listen(rastreamentoProvider, (_, atual) {
      if (_valorAtual(atual) != true) _limparConfirmacao();
    });
    ref.listen(posicaoProvider, (_, atual) {
      if (_valorAtual(atual) == null) _limparConfirmacao();
    });
    final podeEnviar =
        _foto != null &&
        _posicaoConfirmada != null &&
        _valorAtual(rastreamento) == true &&
        _valorAtual(estadoPosicao) != null &&
        !_ocupado &&
        !_enviando;

    return Scaffold(
      appBar: AppBar(title: const Text('Estou vendo fumaça')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Relatar uma ocorrência',
                    style: tema.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'O relato terá uma foto, a localização e uma descrição opcional.',
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4D6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.laranjaEscuro,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Sem internet? O relato fica salvo no celular e é enviado quando a conexão voltar.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _PassoCard(
                    titulo: '1. Foto da ocorrência',
                    icone: Icons.camera_alt_outlined,
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'A foto ajudará a identificar a fumaça ou a queimada.',
                        ),
                        const SizedBox(height: 12),
                        if (_foto == null)
                          Container(
                            height: 116,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3ED),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 32,
                                  color: AppColors.laranjaEscuro,
                                ),
                                SizedBox(height: 8),
                                Text('Nenhuma foto adicionada'),
                              ],
                            ),
                          )
                        else
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _foto!.bytes,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              semanticLabel: 'Foto da ocorrência',
                            ),
                          ),
                        if (_ocupado) ...[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(),
                          const SizedBox(height: 8),
                          const Text('Aguardando ou preparando a foto...'),
                        ],
                        if (_erroFoto != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            _erroFoto!,
                            style: TextStyle(color: tema.colorScheme.error),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _ocupado || _enviando
                              ? null
                              : () => _capturar(OrigemFoto.camera),
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(
                            _foto == null ? 'Tirar foto' : 'Tirar outra foto',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _ocupado || _enviando
                              ? null
                              : () => _capturar(OrigemFoto.galeria),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Escolher da galeria'),
                        ),
                        if (_foto != null)
                          TextButton.icon(
                            onPressed: _ocupado || _enviando
                                ? null
                                : _removerFoto,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remover foto'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PassoCard(
                    titulo: '2. Localização',
                    icone: Icons.location_on_outlined,
                    conteudo: _conteudoLocalizacao(rastreamento, estadoPosicao),
                  ),
                  const SizedBox(height: 12),
                  _PassoCard(
                    titulo: '3. Descrição (opcional)',
                    icone: Icons.edit_note_outlined,
                    conteudo: TextField(
                      controller: _descricao,
                      readOnly: _enviando,
                      maxLines: 3,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Ex.: muita fumaça perto da estrada',
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_erroEnvio != null) ...[
                    Text(
                      _erroEnvio!,
                      style: TextStyle(color: tema.colorScheme.error),
                    ),
                    const SizedBox(height: 8),
                  ],
                  FilledButton.icon(
                    onPressed: podeEnviar ? _enviar : null,
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Enviar relato'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _foto == null
                        ? 'Adicione uma foto para enviar.'
                        : !podeEnviar && !_enviando && !_ocupado
                        ? 'Confirme a localização para enviar.'
                        : 'Os dados escondidos na foto, como o modelo do celular, são apagados.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.cinza),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PassoCard extends StatelessWidget {
  const _PassoCard({
    required this.titulo,
    required this.icone,
    required this.conteudo,
  });

  final String titulo;
  final IconData icone;
  final Widget conteudo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icone, color: AppColors.laranjaEscuro),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            conteudo,
          ],
        ),
      ),
    );
  }
}
