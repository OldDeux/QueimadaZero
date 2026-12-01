import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/foto.dart';
import '../entities/origem_foto.dart';
import '../repositories/camera_repository.dart';
import '../repositories/foto_repository.dart';

/// Tira ou escolhe a foto do relato e já a prepara para envio (#27).
///
/// Devolve `null` quando a pessoa cancela.
class CapturarFoto implements UseCase<Foto?, OrigemFoto> {
  const CapturarFoto(this._camera, this._fotos);

  final CameraRepository _camera;
  final FotoRepository _fotos;

  @override
  Future<Result<Foto?>> call(OrigemFoto origem) async {
    switch (await _camera.capturar(origem)) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: null):
        return const Success(null);
      case Success(:final value?):
        return _fotos.preparar(value);
    }
  }
}
