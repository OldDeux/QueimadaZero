import 'dart:typed_data';

/// Foto do relato, já pronta para enviar ou guardar na fila.
///
/// Está em JPEG, comprimida e sem metadados (EXIF), então não leva a
/// localização gravada pela câmera nem o modelo do celular.
final class Foto {
  const Foto({
    required this.bytes,
    required this.largura,
    required this.altura,
  });

  final Uint8List bytes;
  final int largura;
  final int altura;

  int get tamanhoBytes => bytes.length;
}
