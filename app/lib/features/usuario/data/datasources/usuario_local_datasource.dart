import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';

/// Guarda o nome da pessoa no celular.
abstract interface class UsuarioLocalDataSource {
  Future<String?> lerNome();

  Future<void> salvarNome(String nome);

  Future<void> apagarNome();
}

/// [UsuarioLocalDataSource] com o `shared_preferences`.
class SharedPreferencesUsuarioDataSource implements UsuarioLocalDataSource {
  const SharedPreferencesUsuarioDataSource();

  static const chave = 'usuario.nome';

  @override
  Future<String?> lerNome() async {
    try {
      return await SharedPreferencesAsync().getString(chave);
    } catch (_) {
      throw const CacheException('Não foi possível ler seu nome.');
    }
  }

  @override
  Future<void> salvarNome(String nome) async {
    try {
      await SharedPreferencesAsync().setString(chave, nome);
    } catch (_) {
      throw const CacheException('Não foi possível salvar seu nome.');
    }
  }

  @override
  Future<void> apagarNome() async {
    try {
      await SharedPreferencesAsync().remove(chave);
    } catch (_) {
      throw const CacheException('Não foi possível sair agora.');
    }
  }
}
