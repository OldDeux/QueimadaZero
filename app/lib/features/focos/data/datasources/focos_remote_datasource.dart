import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../models/foco_model.dart';

/// Fonte remota dos focos de queimada.
abstract interface class FocosRemoteDataSource {
  /// Lança [NetworkException] sem internet ou no timeout, e
  /// [ServerException] quando o serviço responde com erro ou com dados
  /// inválidos.
  Future<List<Foco>> buscarFocos(AreaBusca area);
}

/// Focos das últimas 48 horas, de todos os satélites, no GeoServer do
/// Programa Queimadas do INPE (TerraBrasilis).
///
/// A consulta pede só o retângulo em volta da [AreaBusca], para não baixar
/// os focos do Brasil inteiro.
class FocosInpeDataSource implements FocosRemoteDataSource {
  FocosInpeDataSource(this._client, {this.limite = timeout});

  final http.Client _client;

  /// Tempo máximo de espera pela resposta. Os testes usam um menor.
  final Duration limite;

  static const timeout = Duration(seconds: 15);

  /// Monta a URL da consulta WFS com o retângulo da [area].
  static Uri consulta(AreaBusca area) {
    // 1° de latitude tem cerca de 111 km. O de longitude encolhe com o
    // cosseno da latitude.
    final dLat = area.raioKm / 111.32;
    final dLon =
        area.raioKm / (111.32 * math.cos(area.latitude * math.pi / 180));
    String grau(double valor) => valor.toStringAsFixed(4);
    final bbox = [
      grau(area.latitude - dLat),
      grau(area.longitude - dLon),
      grau(area.latitude + dLat),
      grau(area.longitude + dLon),
    ].join(',');

    return Uri.https('terrabrasilis.dpi.inpe.br', '/queimadas/geoserver/wfs', {
      'service': 'WFS',
      'version': '2.0.0',
      'request': 'GetFeature',
      'typeNames': 'dados_abertos:focos_48h_br_todosats',
      'outputFormat': 'application/json',
      'bbox': '$bbox,urn:ogc:def:crs:EPSG::4326',
    });
  }

  @override
  Future<List<Foco>> buscarFocos(AreaBusca area) async {
    final http.Response resposta;
    try {
      resposta = await _client.get(consulta(area)).timeout(limite);
    } on TimeoutException {
      throw const NetworkException('O INPE demorou demais para responder.');
    } on http.ClientException {
      throw const NetworkException(
        'Não foi possível buscar os focos no INPE. Confira sua internet.',
      );
    }

    if (resposta.statusCode != 200) {
      throw ServerException(
        'O INPE respondeu com erro ${resposta.statusCode}.',
        resposta.statusCode,
      );
    }

    try {
      final json = jsonDecode(utf8.decode(resposta.bodyBytes));
      final features = (json as Map<String, dynamic>)['features'] as List;
      return [
        for (final feature in features)
          FocoModel.fromInpe(feature as Map<String, dynamic>),
      ];
    } on FormatException {
      throw const ServerException(_respostaInvalida);
    } on TypeError {
      throw const ServerException(_respostaInvalida);
    }
  }

  static const _respostaInvalida = 'O INPE enviou uma resposta inválida.';
}
