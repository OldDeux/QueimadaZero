import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/qualidade_ar.dart';

/// Guarda a última qualidade do ar que deu certo, para usar quando a API
/// falhar. Segue o mesmo jeito do cache dos focos.
///
/// Fica só o último dado. O cache completo, com leitura offline first, é da
/// issue #18.
abstract interface class QualidadeArLocalDataSource {
  /// Devolve `null` quando não há nada salvo. Lança [CacheException] se não
  /// conseguir ler.
  Future<QualidadeArSalva?> lerUltima();

  /// Lança [CacheException] se não conseguir gravar.
  Future<void> salvar(QualidadeArSalva salva);
}

/// Dado guardado no celular: onde foi medido e a qualidade do ar.
final class QualidadeArSalva {
  const QualidadeArSalva({
    required this.latitude,
    required this.longitude,
    required this.qualidade,
  });

  final double latitude;
  final double longitude;
  final QualidadeAr qualidade;
}

class SharedPreferencesQualidadeArDataSource
    implements QualidadeArLocalDataSource {
  const SharedPreferencesQualidadeArDataSource();

  static const chave = 'qualidade_ar.ultima';

  @override
  Future<QualidadeArSalva?> lerUltima() async {
    try {
      final texto = await SharedPreferencesAsync().getString(chave);
      if (texto == null) return null;
      final json = jsonDecode(texto) as Map<String, dynamic>;
      return QualidadeArSalva(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        qualidade: QualidadeAr(
          indice: json['indice'] as int,
          pm25: (json['pm25'] as num).toDouble(),
          atualizadoEm: DateTime.parse(json['atualizadoEm'] as String),
        ),
      );
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> salvar(QualidadeArSalva salva) async {
    final texto = jsonEncode({
      'latitude': salva.latitude,
      'longitude': salva.longitude,
      'indice': salva.qualidade.indice,
      'pm25': salva.qualidade.pm25,
      'atualizadoEm': salva.qualidade.atualizadoEm.toIso8601String(),
    });
    try {
      await SharedPreferencesAsync().setString(chave, texto);
    } on Exception {
      throw const CacheException();
    }
  }
}
