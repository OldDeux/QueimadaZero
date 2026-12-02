import 'dart:typed_data';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/foto.dart';
import '../../domain/repositories/foto_repository.dart';
import '../datasources/processador_imagem_datasource.dart';

/// Implementação do [FotoRepository] que converte exceções em falhas.
class FotoRepositoryImpl implements FotoRepository {
  const FotoRepositoryImpl(this._processador);

  final ProcessadorImagemDataSource _processador;

  @override
  Future<Result<Foto>> preparar(Uint8List original) async {
    try {
      return Success(await _processador.comprimirSemMetadados(original));
    } on ImagemException {
      return const Failed(ImagemFailure());
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
