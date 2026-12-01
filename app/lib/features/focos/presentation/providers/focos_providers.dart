import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/geo/distancia.dart';

import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../data/datasources/focos_demonstracao_datasource.dart';
import '../../data/datasources/focos_local_datasource.dart';
import '../../data/datasources/focos_remote_datasource.dart';
import '../../data/repositories/focos_demonstracao_repository.dart';
import '../../data/repositories/focos_repository_impl.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/prioridade_foco.dart';
import '../../domain/repositories/focos_repository.dart';
import '../../domain/usecases/classificar_prioridade.dart';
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

// Prioridade dos focos (#23).

/// Índice US AQI onde a pessoa está, usado na prioridade dos focos.
///
/// Fica `null` até a home com a qualidade do ar (#10) entrar na `main`.
/// Depois, basta devolver aqui o índice do provider da qualidade do ar.
final indiceQualidadeArProvider = Provider<int?>((ref) => null);

/// Quantos relatos de fumaça foram agrupados com cada foco, pelo id do foco.
///
/// Fica `null` até o agrupamento de ocorrências (#24) existir.
final denunciasPorFocoProvider = Provider<Map<String, int>?>((ref) => null);

/// Monta o [ContextoPrioridade] de um foco com os dados disponíveis agora.
final contextoPrioridadeProvider =
    Provider<ContextoPrioridade Function(Foco foco, double distanciaKm)>((ref) {
      final indice = ref.watch(indiceQualidadeArProvider);
      final denuncias = ref.watch(denunciasPorFocoProvider);
      return (foco, distanciaKm) => ContextoPrioridade(
        distanciaKm: distanciaKm,
        indiceQualidadeAr: indice,
        denuncias: denuncias == null ? null : denuncias[foco.id] ?? 0,
      );
    });

/// Foco com a distância até a pessoa e a prioridade (#23).
typedef FocoPriorizado = ({
  Foco foco,
  double distanciaKm,
  PrioridadeFoco prioridade,
});

/// Calcula a distância e a prioridade de cada foco e ordena do mais
/// importante para o menos importante; no empate, do mais perto para o mais
/// longe. A lista e o mapa (#11) usam a mesma ordem e as mesmas cores.
final priorizarFocosProvider =
    Provider<List<FocoPriorizado> Function(FocosAtivos ativos)>((ref) {
      final posicao = ref.watch(posicaoProvider).value;
      final area = ref.watch(areaBuscaProvider);
      final contexto = ref.watch(contextoPrioridadeProvider);
      return (ativos) {
        final itens = <FocoPriorizado>[];
        for (final foco in ativos.focos) {
          final distancia = distanciaEmKm(
            posicao?.latitude ?? area?.latitude ?? foco.latitude,
            posicao?.longitude ?? area?.longitude ?? foco.longitude,
            foco.latitude,
            foco.longitude,
          );
          itens.add((
            foco: foco,
            distanciaKm: distancia,
            prioridade: ClassificarPrioridade.classificar(
              foco,
              contexto(foco, distancia),
            ),
          ));
        }
        return itens..sort((a, b) {
          final porPrioridade = b.prioridade.pontuacao.compareTo(
            a.prioridade.pontuacao,
          );
          return porPrioridade != 0
              ? porPrioridade
              : a.distanciaKm.compareTo(b.distanciaKm);
        });
      };
    });
