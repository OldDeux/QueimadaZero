import 'dart:typed_data';

import '../../../../core/result.dart';
import '../entities/foto.dart';

/// Contrato do tratamento da foto do relato.
abstract interface class FotoRepository {
  /// Comprime a foto [original] e tira os metadados dela.
  ///
  /// Devolve `ImagemFailure` quando a foto não pode ser lida.
  Future<Result<Foto>> preparar(Uint8List original);
}
