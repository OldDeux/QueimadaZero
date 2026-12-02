import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/features/focos/data/datasources/focos_remote_datasource.dart';

import '../fakes.dart';

FocosInpeDataSource _fonte(MockClientHandler resposta) =>
    FocosInpeDataSource(MockClient(resposta));

void main() {
  test('pede ao INPE só o retângulo em volta da área', () {
    final url = FocosInpeDataSource.consulta(areaDeTeste);

    expect(url.host, 'terrabrasilis.dpi.inpe.br');
    expect(
      url.queryParameters['typeNames'],
      'dados_abertos:focos_48h_br_todosats',
    );
    // 30 km para cada lado: cerca de 0,27° de latitude.
    expect(
      url.queryParameters['bbox'],
      '-13.2195,-38.7765,-12.6805,-38.2235,urn:ogc:def:crs:EPSG::4326',
    );
  });

  test('devolve os focos da resposta', () async {
    final fonte = _fonte((pedido) async {
      final corpo = jsonEncode({
        'type': 'FeatureCollection',
        'features': [featureInpe(), featureInpe(id: 'outro')],
      });
      return http.Response.bytes(utf8.encode(corpo), 200);
    });

    final focos = await fonte.buscarFocos(areaDeTeste);

    expect(focos.map((f) => f.id), [
      '31311616-9cb9-358e-aacc-aa0fbcfa4e49',
      'outro',
    ]);
    expect(focos.first.local, 'Lauro de Freitas, BA');
  });

  test('erro 500 vira ServerException', () async {
    final fonte = _fonte((_) async => http.Response('erro', 500));

    expect(
      fonte.buscarFocos(areaDeTeste),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'status', 500),
      ),
    );
  });

  test('resposta inválida vira ServerException', () async {
    final fonte = _fonte((_) async => http.Response('<html>', 200));

    expect(fonte.buscarFocos(areaDeTeste), throwsA(isA<ServerException>()));
  });

  test('JSON sem a lista de focos vira ServerException', () async {
    final fonte = _fonte((_) async => http.Response('{"erro": 1}', 200));

    expect(fonte.buscarFocos(areaDeTeste), throwsA(isA<ServerException>()));
  });

  test('falta de rede vira NetworkException', () async {
    final fonte = _fonte((_) => throw http.ClientException('sem rede'));

    expect(fonte.buscarFocos(areaDeTeste), throwsA(isA<NetworkException>()));
  });

  test('INPE que demora demais vira NetworkException', () async {
    final fonte = FocosInpeDataSource(
      MockClient((_) => Completer<http.Response>().future),
      limite: const Duration(milliseconds: 10),
    );

    expect(
      fonte.buscarFocos(areaDeTeste),
      throwsA(
        isA<NetworkException>().having(
          (e) => e.message,
          'mensagem',
          'O INPE demorou demais para responder.',
        ),
      ),
    );
  });
}
