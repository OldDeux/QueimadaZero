import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/mapa_salvo.dart';

/// O armazenamento aberto no main. Nulo quando indisponível.
final mapaSalvoProvider = Provider<CacheStore?>((ref) => null);

/// Consulta local sob demanda; a tela refaz a leitura ao ser aberta.
final resumoMapaSalvoProvider = FutureProvider.autoDispose<ResumoMapaSalvo?>((
  ref,
) async {
  final store = ref.watch(mapaSalvoProvider);
  if (store == null) return null;
  return consultarMapaSalvo(store);
});
