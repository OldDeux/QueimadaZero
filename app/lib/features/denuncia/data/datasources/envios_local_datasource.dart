import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';

/// Guarda os identificadores dos relatos enviados, com a hora do envio.
abstract interface class EnviosLocalDataSource {
  /// Lança [CacheException] se não conseguir ler.
  Future<Map<String, DateTime>> lerEnvios();

  /// Lança [CacheException] se não conseguir gravar.
  Future<void> gravarEnvios(Map<String, DateTime> envios);
}

class SharedPreferencesEnviosDataSource implements EnviosLocalDataSource {
  const SharedPreferencesEnviosDataSource();

  static const chave = 'denuncia.envios';

  @override
  Future<Map<String, DateTime>> lerEnvios() async {
    try {
      final texto = await SharedPreferencesAsync().getString(chave);
      if (texto == null) return {};
      final json = jsonDecode(texto) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          key: DateTime.parse(value as String),
      };
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> gravarEnvios(Map<String, DateTime> envios) async {
    final texto = jsonEncode({
      for (final MapEntry(:key, :value) in envios.entries)
        key: value.toIso8601String(),
    });
    try {
      await SharedPreferencesAsync().setString(chave, texto);
    } on Exception {
      throw const CacheException();
    }
  }
}
