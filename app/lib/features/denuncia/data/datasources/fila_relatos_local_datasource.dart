import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/foto.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_pendente.dart';

/// Guarda a fila de relatos no celular.
abstract interface class FilaRelatosLocalDataSource {
  /// Lança [CacheException] se não conseguir ler.
  Future<List<RelatoPendente>> ler();

  /// Lança [CacheException] se não conseguir gravar.
  Future<void> gravar(List<RelatoPendente> fila);
}

/// Fila no SharedPreferences, com a foto em base64.
///
/// Serve para poucos relatos, que é o caso da fila: ela só cresce enquanto
/// a pessoa está sem internet. O banco local da #18 pode substituí-la.
class SharedPreferencesFilaRelatosDataSource
    implements FilaRelatosLocalDataSource {
  const SharedPreferencesFilaRelatosDataSource();

  static const chave = 'denuncia.fila';

  @override
  Future<List<RelatoPendente>> ler() async {
    try {
      final texto = await SharedPreferencesAsync().getString(chave);
      if (texto == null) return [];
      return [
        for (final item in jsonDecode(texto) as List<dynamic>)
          deJson(item as Map<String, dynamic>),
      ];
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> gravar(List<RelatoPendente> fila) async {
    try {
      await SharedPreferencesAsync().setString(
        chave,
        jsonEncode([for (final relato in fila) paraJson(relato)]),
      );
    } on Exception {
      throw const CacheException();
    }
  }

  static Map<String, Object?> paraJson(RelatoPendente relato) => {
    'id': relato.id.valor,
    'foto': base64Encode(relato.foto.bytes),
    'largura': relato.foto.largura,
    'altura': relato.foto.altura,
    'latitude': relato.latitude,
    'longitude': relato.longitude,
    'criadoEm': relato.criadoEm.toIso8601String(),
    'descricao': relato.descricao,
    'tentativas': relato.tentativas,
  };

  static RelatoPendente deJson(Map<String, dynamic> json) => RelatoPendente(
    id: IdentificadorRelato(json['id'] as String),
    foto: Foto(
      bytes: base64Decode(json['foto'] as String),
      largura: json['largura'] as int,
      altura: json['altura'] as int,
    ),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    criadoEm: DateTime.parse(json['criadoEm'] as String),
    descricao: json['descricao'] as String?,
    tentativas: json['tentativas'] as int? ?? 0,
  );
}
