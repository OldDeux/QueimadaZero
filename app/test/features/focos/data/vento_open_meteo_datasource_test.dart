import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/features/focos/data/datasources/vento_remote_datasource.dart';

import '../fakes.dart';

VentoOpenMeteoDataSource _fonte(MockClientHandler resposta) =>
    VentoOpenMeteoDataSource(MockClient(resposta));

void main() {
  test('pede o vento atual no centro da área, em km/h', () {
    final uri = VentoOpenMeteoDataSource.consulta(areaDeTeste);

    expect(uri.host, 'api.open-meteo.com');
    expect(uri.queryParameters['latitude'], '-12.9500');
    expect(uri.queryParameters['current'], 'wind_speed_10m,wind_direction_10m');
    expect(uri.queryParameters['wind_speed_unit'], 'kmh');
  });

  test('lê a velocidade e de onde o vento vem', () async {
    final fonte = _fonte(
      (_) async => http.Response(
        jsonEncode({
          'current': {'wind_speed_10m': 14.4, 'wind_direction_10m': 120},
        }),
        200,
      ),
    );

    final vento = await fonte.buscarVento(areaDeTeste);

    expect(vento.velocidadeKmh, 14.4);
    expect(vento.direcaoGraus, 120);
    expect(vento.origem, 'sudeste');
  });

  test('erro da API vira ServerException', () {
    final fonte = _fonte((_) async => http.Response('erro', 500));

    expect(fonte.buscarVento(areaDeTeste), throwsA(isA<ServerException>()));
  });

  test('resposta sem o vento vira ServerException', () {
    final fonte = _fonte((_) async => http.Response('{"current": {}}', 200));

    expect(fonte.buscarVento(areaDeTeste), throwsA(isA<ServerException>()));
  });

  test('sem rede ou sem resposta vira NetworkException', () {
    final semRede = _fonte((_) => throw http.ClientException('sem rede'));
    final demorada = VentoOpenMeteoDataSource(
      MockClient((_) => Completer<http.Response>().future),
      limite: const Duration(milliseconds: 10),
    );

    expect(semRede.buscarVento(areaDeTeste), throwsA(isA<NetworkException>()));
    expect(demorada.buscarVento(areaDeTeste), throwsA(isA<NetworkException>()));
  });
}
