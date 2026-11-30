import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/alerta_proximidade.dart';
import '../../domain/entities/preferencias_alerta.dart';
import '../models/alerta_proximidade_model.dart';

/// Guarda no celular o histórico de alertas e as preferências.
abstract interface class AlertasLocalDataSource {
  Future<List<AlertaProximidade>> lerAlertas();

  Future<void> gravarAlertas(List<AlertaProximidade> alertas);

  Future<PreferenciasAlerta> lerPreferencias();

  Future<void> gravarPreferencias(PreferenciasAlerta preferencias);
}

/// [AlertasLocalDataSource] com o `shared_preferences`.
class SharedPreferencesAlertasDataSource implements AlertasLocalDataSource {
  const SharedPreferencesAlertasDataSource();

  static const _historico = 'alertas.historico';
  static const _som = 'alertas.som';
  static const _vibracao = 'alertas.vibracao';

  @override
  Future<List<AlertaProximidade>> lerAlertas() => _tentar(() async {
    final texto = await SharedPreferencesAsync().getString(_historico);
    if (texto == null) return [];
    return [
      for (final item in jsonDecode(texto) as List<Object?>)
        AlertaProximidadeModel.deJson(item! as Map<String, Object?>),
    ];
  });

  @override
  Future<void> gravarAlertas(List<AlertaProximidade> alertas) => _tentar(
    () => SharedPreferencesAsync().setString(
      _historico,
      jsonEncode(alertas.map(AlertaProximidadeModel.paraJson).toList()),
    ),
  );

  @override
  Future<PreferenciasAlerta> lerPreferencias() => _tentar(() async {
    final prefs = SharedPreferencesAsync();
    return PreferenciasAlerta(
      som: await prefs.getBool(_som) ?? true,
      vibracao: await prefs.getBool(_vibracao) ?? true,
    );
  });

  @override
  Future<void> gravarPreferencias(PreferenciasAlerta preferencias) =>
      _tentar(() async {
        final prefs = SharedPreferencesAsync();
        await prefs.setBool(_som, preferencias.som);
        await prefs.setBool(_vibracao, preferencias.vibracao);
      });

  static Future<T> _tentar<T>(Future<T> Function() acao) async {
    try {
      return await acao();
    } catch (_) {
      throw const CacheException('Não foi possível ler os alertas salvos.');
    }
  }
}
