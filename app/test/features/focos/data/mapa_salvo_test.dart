import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/features/focos/data/datasources/mapa_salvo.dart';

const _url = 'https://tile.openstreetmap.org/9/190/270.png';
final _tile = Uint8List.fromList([1, 2, 3, 4]);

/// Servidor de mapas de mentira. Com [semRede], falha como sem internet.
class _ServidorFalso implements HttpClientAdapter {
  bool semRede = false;
  int? erro;
  final pedidos = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    pedidos.add(options);
    if (semRede) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'sem rede',
      );
    }
    if (erro case final status?) {
      return ResponseBody.fromBytes(const [], status);
    }
    if (options.headers['if-none-match'] == '"v1"') {
      return ResponseBody.fromBytes(const [], 304, headers: _cabecalhos);
    }
    return ResponseBody.fromBytes(_tile, 200, headers: _cabecalhos);
  }

  @override
  void close({bool force = false}) {}
}

/// Cabeçalhos como os do OpenStreetMap: validade curta e ETag.
final _cabecalhos = {
  'cache-control': ['max-age=0'],
  'etag': ['"v1"'],
  'content-type': ['image/png'],
};

Future<List<int>?> _baixar(CachedTileProvider provider) async {
  final resposta = await provider.dio.get<List<int>>(
    _url,
    options: Options(responseType: ResponseType.bytes),
  );
  return resposta.data;
}

void main() {
  late _ServidorFalso servidor;
  late CachedTileProvider provider;
  late MemCacheStore store;

  setUp(() {
    servidor = _ServidorFalso();
    store = MemCacheStore();
    provider = tileProviderComMapaSalvo(
      store,
      dio: Dio()..httpClientAdapter = servidor,
    ) as CachedTileProvider;
  });

  test('resume somente os trechos guardados no cache', () async {
    expect((await consultarMapaSalvo(store)).quantidade, 0);

    await _baixar(provider);
    final resumo = await consultarMapaSalvo(store);

    expect(resumo.quantidade, 1);
    expect(resumo.ultimoRegistro, isNotNull);
    expect(servidor.pedidos, hasLength(1));
  });

  test('não inclui trechos vencidos no resumo', () async {
    await _baixar(provider);
    final registros = await store.getFromPath(RegExp(r'.*'));
    await store.set(
      registros.single.copyWith(
        maxStale: DateTime.now().subtract(const Duration(days: 1)),
      ),
    );

    expect((await consultarMapaSalvo(store)).quantidade, 0);
  });

  test('sem internet, usa o pedaço do mapa já visto', () async {
    expect(await _baixar(provider), _tile);

    servidor.semRede = true;

    expect(await _baixar(provider), _tile);
  });

  test('com o servidor fora do ar, usa o pedaço salvo', () async {
    await _baixar(provider);

    servidor.erro = 503;

    expect(await _baixar(provider), _tile);
  });

  test('com internet, confere o pedaço vencido antes de usar', () async {
    // A política do OpenStreetMap pede pedidos condicionais com a ETag.
    await _baixar(provider);

    expect(await _baixar(provider), _tile);
    expect(servidor.pedidos, hasLength(2));
    expect(servidor.pedidos.last.headers['if-none-match'], '"v1"');
  });

  test('pedaço nunca visto não aparece sem internet', () async {
    servidor.semRede = true;

    expect(() => _baixar(provider), throwsA(isA<DioException>()));
  });

  test('o mapa salvo dura mais que os 7 dias pedidos pelo OSM', () {
    expect(validadeMapaSalvo, greaterThanOrEqualTo(const Duration(days: 7)));
  });
}
