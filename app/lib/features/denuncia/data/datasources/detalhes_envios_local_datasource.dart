import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/relato_enviado.dart';

/// Guarda a posição, a hora e a descrição dos relatos enviados (#82), pelo
/// id. Fica separado do registro de envios (#28), que só diz o que já foi.
abstract interface class DetalhesEnviosLocalDataSource {
  /// Lança [CacheException] se não conseguir ler.
  Future<Map<String, DetalhesRelato>> ler();

  /// Lança [CacheException] se não conseguir gravar.
  Future<void> gravar(Map<String, DetalhesRelato> detalhes);

  Future<Set<String>> lerExcluidos();
  Future<void> gravarExcluidos(Set<String> ids);
}

class SharedPreferencesDetalhesEnviosDataSource
    implements DetalhesEnviosLocalDataSource {
  const SharedPreferencesDetalhesEnviosDataSource();

  static const chave = 'denuncia.detalhes_envios';
  static const chaveExcluidos = 'denuncia.historico_excluidos';

  @override
  Future<Set<String>> lerExcluidos() async {
    try {
      final ids = await SharedPreferencesAsync().getStringList(chaveExcluidos);
      return (ids ?? const <String>[]).toSet();
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> gravarExcluidos(Set<String> ids) async {
    try {
      await SharedPreferencesAsync().setStringList(
        chaveExcluidos,
        ids.toList(),
      );
    } on Exception {
      throw const CacheException();
    }
  }

  @override
  Future<Map<String, DetalhesRelato>> ler() async {
    try {
      final texto = await SharedPreferencesAsync().getString(chave);
      if (texto == null) return {};
      final json = jsonDecode(texto) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          key: _deJson(value as Map<String, dynamic>),
      };
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> gravar(Map<String, DetalhesRelato> detalhes) async {
    final texto = jsonEncode({
      for (final MapEntry(:key, :value) in detalhes.entries)
        key: _paraJson(value),
    });
    try {
      await SharedPreferencesAsync().setString(chave, texto);
    } on Exception {
      throw const CacheException();
    }
  }

  static Map<String, Object> _paraJson(DetalhesRelato d) => {
    'latitude': d.latitude,
    'longitude': d.longitude,
    'relatadoEm': d.relatadoEm.toIso8601String(),
    'descricao': ?d.descricao,
    'confirmadoEm': ?d.confirmadoEm?.toIso8601String(),
  };

  static DetalhesRelato _deJson(Map<String, dynamic> json) => DetalhesRelato(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    relatadoEm: DateTime.parse(json['relatadoEm'] as String),
    descricao: json['descricao'] as String?,
    confirmadoEm: switch (json['confirmadoEm']) {
      final String texto => DateTime.parse(texto),
      _ => null,
    },
  );
}
