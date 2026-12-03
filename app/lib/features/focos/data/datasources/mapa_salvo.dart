import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:path_provider/path_provider.dart';

/// Por quanto tempo um pedaço do mapa já visto fica guardado para abrir sem
/// internet (#19). A política do OpenStreetMap pede pelo menos 7 dias.
const validadeMapaSalvo = Duration(days: 30);

/// Respostas de erro do servidor de mapas que usam o pedaço salvo, quando
/// houver.
const errosQueUsamMapaSalvo = [404, 429, 500, 502, 503, 504];

/// Abre o lugar onde os pedaços do mapa ficam guardados e apaga os vencidos.
///
/// No celular, fica numa pasta do app. Na Web, no armazenamento do
/// navegador.
Future<CacheStore> abrirMapaSalvo() async {
  final pasta = kIsWeb
      ? null
      : '${(await getApplicationSupportDirectory()).path}/mapa';
  final store = HiveCacheStore(pasta, hiveBoxName: 'mapa');
  await store.clean(staleOnly: true);
  return store;
}

/// Fonte dos pedaços do mapa que guarda no celular os que a pessoa já viu.
///
/// A política do OpenStreetMap proíbe baixar áreas que a pessoa não está
/// vendo, então só o que já apareceu na tela fica salvo. Com internet, segue
/// a validade que o servidor manda e confere de novo o que venceu. Sem
/// internet, ou com o servidor fora do ar, usa o pedaço salvo.
TileProvider tileProviderComMapaSalvo(CacheStore store, {Dio? dio}) =>
    CachedTileProvider(
      store: store,
      dio: dio,
      cachePolicy: CachePolicy.request,
      maxStale: validadeMapaSalvo,
      hitCacheOnErrorCodes: errosQueUsamMapaSalvo,
    );

/// Resumo dos trechos efetivamente guardados, sem solicitar novos tiles.
typedef ResumoMapaSalvo = ({int quantidade, DateTime? ultimoRegistro});

Future<ResumoMapaSalvo> consultarMapaSalvo(CacheStore store) async {
  final registros = await store.getFromPath(
    RegExp(r'^https://tile\.openstreetmap\.org/\d+/\d+/\d+\.png$'),
  );
  var quantidade = 0;
  DateTime? ultimoRegistro;
  for (final registro in registros) {
    final uri = Uri.tryParse(registro.url);
    if (uri?.host != 'tile.openstreetmap.org' ||
        registro.statusCode != 200 ||
        registro.isStaled() ||
        !(registro.content?.isNotEmpty ?? false)) {
      continue;
    }
    quantidade++;
    if (ultimoRegistro == null ||
        registro.responseDate.isAfter(ultimoRegistro)) {
      ultimoRegistro = registro.responseDate;
    }
  }
  return (quantidade: quantidade, ultimoRegistro: ultimoRegistro);
}
