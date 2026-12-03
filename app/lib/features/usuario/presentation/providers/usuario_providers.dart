import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/datasources/usuario_local_datasource.dart';
import '../../data/repositories/usuario_repository_impl.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';
import '../../domain/usecases/buscar_usuario.dart';
import '../../domain/usecases/entrar.dart';
import '../../domain/usecases/sair.dart';

// Injeção de dependências. Nos testes, troque a fonte de dados com
// `overrideWithValue`.

final usuarioLocalDataSourceProvider = Provider<UsuarioLocalDataSource>(
  (ref) => const SharedPreferencesUsuarioDataSource(),
);

final usuarioRepositoryProvider = Provider<UsuarioRepository>(
  (ref) => UsuarioRepositoryImpl(ref.watch(usuarioLocalDataSourceProvider)),
);

final buscarUsuarioProvider = Provider(
  (ref) => BuscarUsuario(ref.watch(usuarioRepositoryProvider)),
);

final entrarProvider = Provider(
  (ref) => Entrar(ref.watch(usuarioRepositoryProvider)),
);

final sairProvider = Provider(
  (ref) => Sair(ref.watch(usuarioRepositoryProvider)),
);

// Estado das telas.

/// Quem está usando o app, ou `null` antes de entrar.
///
/// O roteador olha para este provider: sem usuário, abre a tela de entrada.
final usuarioProvider = AsyncNotifierProvider<UsuarioNotifier, Usuario?>(
  UsuarioNotifier.new,
);

class UsuarioNotifier extends AsyncNotifier<Usuario?> {
  @override
  Future<Usuario?> build() async {
    final resultado = await ref.read(buscarUsuarioProvider)(const NoParams());
    // Se não der para ler o nome, a pessoa digita de novo.
    return resultado.fold((_) => null, (usuario) => usuario);
  }

  /// Confere e salva o nome. Devolve a falha para a tela mostrar o erro.
  Future<Result<Usuario>> entrar(String nome) async {
    final resultado = await ref.read(entrarProvider)(nome);
    if (resultado case Success(value: final usuario)) {
      state = AsyncData(usuario);
    }
    return resultado;
  }

  Future<Result<void>> sair() async {
    final resultado = await ref.read(sairProvider)(const NoParams());
    if (resultado is Success) state = const AsyncData(null);
    return resultado;
  }
}
