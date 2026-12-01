import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/foto.dart';
import '../providers/captura_foto_provider.dart';
import '../providers/denuncia_providers.dart';

/// Fluxo de relato com captura e tratamento da foto.
class RelatarPage extends ConsumerStatefulWidget {
  const RelatarPage({super.key});

  @override
  ConsumerState<RelatarPage> createState() => _RelatarPageState();
}

class _RelatarPageState extends ConsumerState<RelatarPage> {
  Foto? _foto;
  bool _ocupado = false;
  String? _erroFoto;

  Future<void> _capturar(ImageSource origem) async {
    if (_ocupado) return;
    setState(() {
      _ocupado = true;
      _erroFoto = null;
    });

    try {
      final bytesDaCamera = await ref.read(capturarFotoProvider)(origem);
      if (!mounted || bytesDaCamera == null) return;

      final resultado = await ref.read(prepararFotoProvider)(bytesDaCamera);
      if (!mounted) return;
      final foto = resultado.getOrThrow();
      setState(() => _foto = foto);
    } on Failure catch (falha) {
      if (mounted) setState(() => _erroFoto = falha.message);
    } catch (_) {
      if (mounted) {
        setState(() {
          _erroFoto = 'Não foi possível adicionar a foto. Tente novamente.';
        });
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _removerFoto() {
    setState(() {
      _foto = null;
      _erroFoto = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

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
                            'Você já pode adicionar uma foto. O GPS e o envio ainda estão em desenvolvimento.',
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
                          onPressed: _ocupado
                              ? null
                              : () => _capturar(ImageSource.camera),
                          icon: const Icon(Icons.add_a_photo_outlined),
                          label: Text(
                            _foto == null ? 'Tirar foto' : 'Tirar outra foto',
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _ocupado
                              ? null
                              : () => _capturar(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Escolher da galeria'),
                        ),
                        if (_foto != null)
                          TextButton.icon(
                            onPressed: _ocupado ? null : _removerFoto,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remover foto'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _PassoCard(
                    titulo: '2. Localização',
                    icone: Icons.location_on_outlined,
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Localização ainda não capturada',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Quando o GPS estiver disponível, você poderá confirmar o local antes do envio.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _PassoCard(
                    titulo: '3. Descrição (opcional)',
                    icone: Icons.edit_note_outlined,
                    conteudo: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          maxLines: 3,
                          maxLength: 200,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'Ex.: muita fumaça perto da estrada',
                          ),
                        ),
                        Text(
                          'O texto preenchido aqui ainda não é salvo.',
                          style: TextStyle(color: AppColors.cinza),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.send_outlined),
                    label: const Text('Enviar relato (em breve)'),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'O envio real e a fila para uso sem internet ainda serão implementados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.cinza),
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
