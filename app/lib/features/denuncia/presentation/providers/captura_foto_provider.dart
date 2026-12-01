import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// A fonte da foto pode ser substituída nos testes, sem abrir a câmera real.
final capturarFotoProvider = Provider<Future<Uint8List?> Function(ImageSource)>(
  (ref) {
    final picker = ImagePicker();
    return (origem) async {
      final arquivo = await picker.pickImage(
        source: origem,
        requestFullMetadata: false,
      );
      if (arquivo == null) return null;
      return arquivo.readAsBytes();
    };
  },
);
