import 'dart:typed_data';

import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/foto.dart';
import '../repositories/foto_repository.dart';

/// Prepara a foto tirada no relato antes de enviar ou enfileirar: comprime e
/// remove os metadados.
///
/// O relato é anônimo (#26). O EXIF de uma foto de celular guarda a
/// localização exata, a data e o modelo do aparelho, que poderiam
/// identificar quem relatou. O GPS do relato vai separado, só com o que a
/// pessoa confirmou na tela.
class PrepararFoto implements UseCase<Foto, Uint8List> {
  const PrepararFoto(this._repository);

  final FotoRepository _repository;

  @override
  Future<Result<Foto>> call(Uint8List original) =>
      _repository.preparar(original);
}
