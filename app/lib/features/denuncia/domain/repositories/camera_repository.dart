import 'dart:typed_data';

import '../../../../core/result.dart';
import '../entities/origem_foto.dart';

/// Contrato da captura da foto do relato.
abstract interface class CameraRepository {
  /// Abre a câmera ou a galeria. Devolve `null` quando a pessoa cancela e
  /// `CameraFailure` quando não dá para abrir.
  Future<Result<Uint8List?>> capturar(OrigemFoto origem);
}
