import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../../core/geo/distancia.dart';

import '../../../denuncia/presentation/providers/relatos_providers.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../../qualidade_ar/presentation/providers/qualidade_ar_providers.dart';
import '../../data/datasources/focos_demonstracao_datasource.dart';
import '../../data/datasources/focos_local_datasource.dart';
import '../../data/datasources/focos_remote_datasource.dart';
import '../../data/datasources/vento_remote_datasource.dart';
import '../../data/repositories/focos_demonstracao_repository.dart';
import '../../data/repositories/focos_repository_impl.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/prioridade_foco.dart';
import '../../domain/repositories/focos_repository.dart';
import '../../domain/usecases/classificar_prioridade.dart';
import '../../domain/usecases/estimar_fumaca.dart';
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

final ventoRemoteDataSourceProvider = Provider<VentoRemoteDataSource>(
  (ref) => VentoOpenMeteoDataSource(ref.watch(httpClientProvider)),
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
    vento: ref.watch(ventoRemoteDataSourceProvider),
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
final focosAtivosProvider = StreamProvider<FocosAtivos?>((ref) {
  final area = ref.watch(areaBuscaProvider);
  if (area == null) return Stream.value(null);

  final timer = Timer(intervaloAtualizacao, ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  return ref
      .watch(listarFocosAtivosProvider)
      .acompanhar(area)
      .map((resultado) => resultado.getOrThrow());
});

// Fumaça estimada pelo vento (#25).

/// Hora atual. Nos testes, troque por uma fixa.
final agoraProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Áreas de fumaça estimadas pelo id do foco. Vazio com dados atuais: só há
/// estimativa quando o INPE não atualizou e os focos são os salvos.
///
/// Recalcula a cada atualização dos focos (a cada 10 minutos), então a área
/// cresce com o tempo sem dados novos.
final fumacaEstimadaProvider = Provider<Map<String, FumacaEstimada>>((ref) {
  final ativos = ref.watch(focosAtivosProvider).value;
  if (ativos == null) return const {};
  return EstimarFumaca.estimar(ativos, ref.watch(agoraProvider)());
});

// Prioridade dos focos (#23).

/// Índice US AQI onde a pessoa está, usado na prioridade dos focos (#17).
///
/// Vem da mesma consulta do card de qualidade do ar. Fica `null` enquanto
/// carrega ou se não houver dado, e aí a prioridade deixa o ar fora da conta.
final indiceQualidadeArProvider = Provider<int?>(
  (ref) => ref.watch(qualidadeArAtualProvider).value?.indice,
);

/// Quantos relatos de fumaça foram agrupados com cada foco, pelo id do foco
/// (#24).
///
/// Fica `null` enquanto não há fonte de relatos (#26) ou eles ainda estão
/// carregando. Aí a prioridade deixa os relatos fora da conta.
final denunciasPorFocoProvider = Provider<Map<String, int>?>(
  (ref) => ref.watch(relatosAgrupadosProvider).value?.relatosPorFoco,
);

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

  /// Relatos de fumaça agrupados com o foco (#24).
  int relatos,

  /// `true` quando a [distanciaKm] é até a fumaça estimada pelo vento (#25),
  /// e não até o foco.
  bool estimado,
});

/// Distância da pessoa até um ponto. Sem a posição exata, usa o centro da
/// área de busca.
final distanciaAtePessoaProvider =
    Provider<double Function(double latitude, double longitude)>((ref) {
      final posicao = ref.watch(posicaoProvider).value;
      final area = ref.watch(areaBuscaProvider);
      return (latitude, longitude) => distanciaEmKm(
        posicao?.latitude ?? area?.latitude ?? latitude,
        posicao?.longitude ?? area?.longitude ?? longitude,
        latitude,
        longitude,
      );
    });

/// Calcula a distância e a prioridade de cada foco e ordena do mais
/// importante para o menos importante; no empate, do mais perto para o mais
/// longe. A lista e o mapa (#11) usam a mesma ordem e as mesmas cores.
final priorizarFocosProvider =
    Provider<List<FocoPriorizado> Function(FocosAtivos ativos)>((ref) {
      final distanciaAte = ref.watch(distanciaAtePessoaProvider);
      final contexto = ref.watch(contextoPrioridadeProvider);
      final relatos = ref.watch(denunciasPorFocoProvider);
      final fumaca = ref.watch(fumacaEstimadaProvider);
      final posicao = ref.watch(posicaoProvider).value;
      return (ativos) {
        final itens = <FocoPriorizado>[];
        for (final foco in ativos.focos) {
          final estimada = posicao == null ? null : fumaca[foco.id];
          final distancia =
              estimada?.distanciaAte(posicao!.latitude, posicao.longitude) ??
              distanciaAte(foco.latitude, foco.longitude);
          itens.add((
            foco: foco,
            distanciaKm: distancia,
            prioridade: ClassificarPrioridade.classificar(
              foco,
              contexto(foco, distancia),
            ),
            relatos: relatos?[foco.id] ?? 0,
            estimado: estimada != null,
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
