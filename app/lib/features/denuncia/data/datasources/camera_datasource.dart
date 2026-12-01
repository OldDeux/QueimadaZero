import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../../domain/entities/origem_foto.dart';
import 'processador_imagem_datasource.dart';

/// Abre a câmera ou a galeria do celular.
abstract interface class CameraDataSource {
  /// Devolve os bytes da foto, ou `null` se a pessoa cancelar.
  Future<Uint8List?> capturar(OrigemFoto origem);
}

class ImagePickerCameraDataSource implements CameraDataSource {
  ImagePickerCameraDataSource([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> capturar(OrigemFoto origem) async {
    final arquivo = await _picker.pickImage(
      source: switch (origem) {
        OrigemFoto.camera => ImageSource.camera,
        OrigemFoto.galeria => ImageSource.gallery,
      },
      // O próprio sistema já reduz a foto, sem trazer 12 MP para a memória.
      // O tratamento (#27) continua garantindo o tamanho e o EXIF.
      maxWidth: ladoMaximoPx.toDouble(),
      maxHeight: ladoMaximoPx.toDouble(),
      requestFullMetadata: false,
    );
    return arquivo?.readAsBytes();
  }
}
