import 'dart:typed_data';

import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/origem_foto.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_datasource.dart';

/// Implementação do [CameraRepository] que converte erros em falhas.
class CameraRepositoryImpl implements CameraRepository {
  const CameraRepositoryImpl(this._camera);

  final CameraDataSource _camera;

  @override
  Future<Result<Uint8List?>> capturar(OrigemFoto origem) async {
    try {
      return Success(await _camera.capturar(origem));
    } catch (_) {
      // Sem permissão, sem câmera ou erro do plugin.
      return const Failed(CameraFailure());
    }
  }
}
