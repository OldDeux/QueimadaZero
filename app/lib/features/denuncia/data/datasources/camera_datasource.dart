import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../../domain/entities/origem_foto.dart';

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
      requestFullMetadata: false,
    );
    return arquivo?.readAsBytes();
  }
}
