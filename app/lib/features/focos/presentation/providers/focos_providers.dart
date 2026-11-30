import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../data/datasources/focos_demonstracao_datasource.dart';
import '../../data/datasources/focos_local_datasource.dart';
import '../../data/datasources/focos_remote_datasource.dart';
import '../../data/repositories/focos_demonstracao_repository.dart';
import '../../data/repositories/focos_repository_impl.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/repositories/focos_repository.dart';
import '../../domain/usecases/listar_focos_ativos.dart';

// Injeção de dependências: fontes -> repositório -> caso de uso.
// Nos testes, troque qualquer elo com `overrideWithValue`.

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final focosRemoteDataSourceProvider = Provider<FocosRemoteDataSource>(
  (ref) => FocosInpeDataSource(ref.watch(httpClientProvider)),
);

final focosLocalDataSourceProvider = Provider<FocosLocalDataSource>(
  (ref) => const SharedPreferencesFocosDataSource(),
);

final focosRepositoryProvider = Provider<FocosRepository>((ref) {
  if (FocosDemonstracaoDataSource.ativa) {
    return const FocosDemonstracaoRepository();
  }
  return FocosRepositoryImpl(
    ref.watch(focosRemoteDataSourceProvider),
    ref.watch(focosLocalDataSourceProvider),
  );
});

final listarFocosAtivosProvider = Provider(
  (ref) => ListarFocosAtivos(ref.watch(focosRepositoryProvider)),
);

// Estado das telas.

/// Área em volta da pessoa onde os focos são buscados, ou `null` com a
/// localização desligada (#20).
///
/// A posição é arredondada, então andar alguns metros não gera uma nova
/// consulta ao INPE.
final areaBuscaProvider = Provider<AreaBusca?>((ref) {
  return ref.watch(
    posicaoProvider.select((posicao) {
      final valor = posicao.value;
      if (valor == null) return null;
      return AreaBusca.emVoltaDe(valor.latitude, valor.longitude);
    }),
  );
});

/// De quanto em quanto tempo a lista é atualizada. O INPE publica focos
/// novos a cada 10 minutos.
const intervaloAtualizacao = Duration(minutes: 10);

/// Focos ativos perto da pessoa, ou `null` com a localização desligada.
///
/// Em caso de falha sem cache, a tela recebe `AsyncError` com a
/// [Failure](../../../../core/error/failures.dart).
final focosAtivosProvider = FutureProvider<FocosAtivos?>((ref) async {
  final area = ref.watch(areaBuscaProvider);
  if (area == null) return null;

  final timer = Timer(intervaloAtualizacao, ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final resultado = await ref.watch(listarFocosAtivosProvider)(area);
  return resultado.getOrThrow();
});
