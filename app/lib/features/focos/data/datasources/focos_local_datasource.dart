import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/vento.dart';
import '../models/foco_model.dart';

/// Guarda a última busca de focos que deu certo, para usar quando o INPE
/// falhar.
///
/// Fica só a última área consultada. O cache completo dos dados ambientais,
/// com leitura offline first, é da issue #18.
abstract interface class FocosLocalDataSource {
  /// Devolve `null` quando não há nada salvo. Lança [CacheException] se não
  /// conseguir ler.
  Future<FocosSalvos?> lerUltimaBusca();

  /// Lança [CacheException] se não conseguir gravar.
  Future<void> salvarBusca(FocosSalvos busca);
}

/// Busca guardada no celular: a área e os focos encontrados nela.
final class FocosSalvos {
  const FocosSalvos({required this.area, required this.focos});

  final AreaBusca area;
  final FocosAtivos focos;
}

class SharedPreferencesFocosDataSource implements FocosLocalDataSource {
  const SharedPreferencesFocosDataSource();

  static const chave = 'focos.ultima_busca';

  @override
  Future<FocosSalvos?> lerUltimaBusca() async {
    try {
      final texto = await SharedPreferencesAsync().getString(chave);
      if (texto == null) return null;
      final json = jsonDecode(texto) as Map<String, dynamic>;
      final vento = json['vento'] as Map<String, dynamic>?;
      return FocosSalvos(
        area: AreaBusca(
          latitude: (json['latitude'] as num).toDouble(),
          longitude: (json['longitude'] as num).toDouble(),
          raioKm: (json['raioKm'] as num).toDouble(),
        ),
        focos: FocosAtivos(
          atualizadoEm: DateTime.parse(json['atualizadoEm'] as String),
          vento: vento == null
              ? null
              : Vento(
                  velocidadeKmh: (vento['velocidadeKmh'] as num).toDouble(),
                  direcaoGraus: (vento['direcaoGraus'] as num).toDouble(),
                ),
          focos: [
            for (final foco in json['focos'] as List)
              FocoModel.fromJson(foco as Map<String, dynamic>),
          ],
        ),
      );
    } on Exception {
      throw const CacheException();
    } on TypeError {
      throw const CacheException();
    }
  }

  @override
  Future<void> salvarBusca(FocosSalvos busca) async {
    final texto = jsonEncode({
      'latitude': busca.area.latitude,
      'longitude': busca.area.longitude,
      'raioKm': busca.area.raioKm,
      'atualizadoEm': busca.focos.atualizadoEm.toIso8601String(),
      'focos': [for (final foco in busca.focos.focos) FocoModel.toJson(foco)],
      if (busca.focos.vento case final vento?)
        'vento': {
          'velocidadeKmh': vento.velocidadeKmh,
          'direcaoGraus': vento.direcaoGraus,
        },
    });
    try {
      await SharedPreferencesAsync().setString(chave, texto);
    } on Exception {
      throw const CacheException();
    }
  }
}
