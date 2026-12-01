import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/camera_datasource.dart';
import '../../data/datasources/envios_local_datasource.dart';
import '../../data/datasources/processador_imagem_datasource.dart';
import '../../data/repositories/camera_repository_impl.dart';
import '../../data/repositories/envios_repository_impl.dart';
import '../../data/repositories/foto_repository_impl.dart';
import '../../domain/repositories/camera_repository.dart';
import '../../domain/repositories/envios_repository.dart';
import '../../domain/repositories/foto_repository.dart';
import '../../domain/usecases/capturar_foto.dart';
import '../../domain/usecases/evitar_envio_duplicado.dart';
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

final cameraDataSourceProvider = Provider<CameraDataSource>(
  (ref) => ImagePickerCameraDataSource(),
);

final cameraRepositoryProvider = Provider<CameraRepository>(
  (ref) => CameraRepositoryImpl(ref.watch(cameraDataSourceProvider)),
);

/// Tira ou escolhe a foto do relato (#12) e já a prepara (#27).
final capturarFotoProvider = Provider(
  (ref) => CapturarFoto(
    ref.watch(cameraRepositoryProvider),
    ref.watch(fotoRepositoryProvider),
  ),
);

final enviosLocalDataSourceProvider = Provider<EnviosLocalDataSource>(
  (ref) => const SharedPreferencesEnviosDataSource(),
);

final enviosRepositoryProvider = Provider<EnviosRepository>(
  (ref) => EnviosRepositoryImpl(ref.watch(enviosLocalDataSourceProvider)),
);

/// Use no envio (#26) e na fila (#29), com o `IdentificadorRelato.daFoto`:
///
/// ```dart
/// final id = IdentificadorRelato.daFoto(foto);
/// if ((await ref.read(relatoJaEnviadoProvider)(id)).getOrThrow()) return;
/// // ... grava no Firestore com o id.valor como id do documento ...
/// await ref.read(registrarEnvioProvider)(id);
/// ```
final relatoJaEnviadoProvider = Provider(
  (ref) => RelatoJaEnviado(ref.watch(enviosRepositoryProvider)),
);

final registrarEnvioProvider = Provider(
  (ref) => RegistrarEnvio(ref.watch(enviosRepositoryProvider)),
);
