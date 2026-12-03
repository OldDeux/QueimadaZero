import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/vento.dart';

/// Vento atual no lugar da busca (#25).
abstract interface class VentoRemoteDataSource {
  /// Lança [NetworkException] sem internet ou no timeout, e
  /// [ServerException] quando a API responde com erro ou formato inesperado.
  Future<Vento> buscarVento(AreaBusca area);
}

/// Vento da previsão da Open-Meteo, sem chave de API. A licença (CC BY 4.0)
/// pede o crédito, que fica em `docs/fumaca-vento.md`.
class VentoOpenMeteoDataSource implements VentoRemoteDataSource {
  VentoOpenMeteoDataSource(this._client, {this.limite = timeout});

  final http.Client _client;
  final Duration limite;

  static const timeout = Duration(seconds: 10);

  static Uri consulta(AreaBusca area) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': area.latitude.toStringAsFixed(4),
        'longitude': area.longitude.toStringAsFixed(4),
        'current': 'wind_speed_10m,wind_direction_10m',
        'wind_speed_unit': 'kmh',
      });

  @override
  Future<Vento> buscarVento(AreaBusca area) async {
    final http.Response resposta;
    try {
      resposta = await _client.get(consulta(area)).timeout(limite);
    } on TimeoutException {
      throw const NetworkException('O vento demorou demais para chegar.');
    } on http.ClientException {
      throw const NetworkException();
    }
    if (resposta.statusCode != 200) {
      throw ServerException(
        'A previsão do vento respondeu com erro ${resposta.statusCode}.',
        resposta.statusCode,
      );
    }
    try {
      final json = jsonDecode(resposta.body) as Map<String, dynamic>;
      final atual = json['current'] as Map<String, dynamic>;
      return Vento(
        velocidadeKmh: (atual['wind_speed_10m'] as num).toDouble(),
        direcaoGraus: (atual['wind_direction_10m'] as num).toDouble(),
      );
    } on Object {
      throw const ServerException('O vento veio num formato inesperado.');
    }
  }
}
