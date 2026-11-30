import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/processador_imagem_datasource.dart';
import '../../data/repositories/foto_repository_impl.dart';
import '../../domain/repositories/foto_repository.dart';
import '../../domain/usecases/preparar_foto.dart';

// Injeção de dependências: fonte -> repositório -> caso de uso.
// Nos testes, troque qualquer elo com `overrideWithValue`.

final processadorImagemProvider = Provider<ProcessadorImagemDataSource>(
  (ref) => const ImagePackageProcessador(),
);

final fotoRepositoryProvider = Provider<FotoRepository>(
  (ref) => FotoRepositoryImpl(ref.watch(processadorImagemProvider)),
);

/// Use depois de tirar a foto (#12) e antes de enviar (#26) ou enfileirar
/// (#29):
///
/// ```dart
/// final resultado = await ref.read(prepararFotoProvider)(bytesDaCamera);
/// ```
final prepararFotoProvider = Provider(
  (ref) => PrepararFoto(ref.watch(fotoRepositoryProvider)),
);
