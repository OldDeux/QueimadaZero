import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../localizacao/domain/entities/posicao.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../data/datasources/qualidade_ar_local_datasource.dart';
import '../../data/datasources/qualidade_ar_remote_datasource.dart';
import '../../data/repositories/qualidade_ar_repository_impl.dart';
import '../../domain/entities/qualidade_ar.dart';
import '../../domain/repositories/qualidade_ar_repository.dart';
import '../../domain/usecases/buscar_qualidade_ar.dart';

// Injeção de dependências: fontes de dados -> repositório -> caso de uso.
// Nos testes, troque qualquer elo com `overrideWithValue`.

final qualidadeArHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final qualidadeArRemoteDataSourceProvider =
    Provider<QualidadeArRemoteDataSource>(
      (ref) => QualidadeArRemoteDataSourceImpl(
        ref.watch(qualidadeArHttpClientProvider),
      ),
    );

final qualidadeArLocalDataSourceProvider = Provider<QualidadeArLocalDataSource>(
  (ref) => const SharedPreferencesQualidadeArDataSource(),
);

final qualidadeArRepositoryProvider = Provider<QualidadeArRepository>(
  (ref) => QualidadeArRepositoryImpl(
    ref.watch(qualidadeArRemoteDataSourceProvider),
    ref.watch(qualidadeArLocalDataSourceProvider),
  ),
);

final buscarQualidadeArProvider = Provider<BuscarQualidadeAr>(
  (ref) => BuscarQualidadeAr(ref.watch(qualidadeArRepositoryProvider)),
);

// Estado da tela.

/// Centro de Aracaju, usado só quando não há localização. É uma posição fixa:
/// a precisão e o horário não são usados na consulta.
final posicaoAracaju = Posicao(
  latitude: -10.9472,
  longitude: -37.0731,
  precisaoMetros: 0,
  horario: DateTime.utc(2026),
);

/// Onde a qualidade do ar é consultada e o nome que aparece no card.
typedef LocalQualidadeAr = ({String nome, Posicao posicao});

/// A posição do GPS (#20), como na lista de focos. Com a localização
/// desligada ou ainda sem sinal, usa Aracaju.
///
/// A posição é arredondada (uns 1 km), então andar alguns metros não gera
/// uma nova consulta à API.
final localQualidadeArProvider = Provider<LocalQualidadeAr>((ref) {
  final arredondada = ref.watch(
    posicaoProvider.select((posicao) {
      final valor = posicao.value;
      if (valor == null) return null;
      return (
        latitude: _arredondar(valor.latitude),
        longitude: _arredondar(valor.longitude),
      );
    }),
  );
  if (arredondada == null) return (nome: 'Aracaju', posicao: posicaoAracaju);
  return (nome: 'Perto de você', posicao: ref.read(posicaoProvider).value!);
});

double _arredondar(double grau) => (grau * 100).roundToDouble() / 100;

/// De quanto em quanto tempo a qualidade do ar é atualizada sozinha, como
/// pede o enunciado (#17).
const intervaloQualidadeAr = Duration(minutes: 5);

/// Qualidade do ar atual onde a pessoa está. O card da Home e a aba
/// "Qualidade do ar" usam este mesmo provider.
///
/// Busca de novo a cada [intervaloQualidadeAr]. Se a API falhar, o
/// repositório devolve o último dado salvo no celular ([QualidadeAr.doCache]).
/// E ao recarregar, o Riverpod mantém o último valor na tela se a nova busca
/// falhar.
final qualidadeArAtualProvider = StreamProvider<QualidadeAr>((ref) {
  final timer = Timer(intervaloQualidadeAr, ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final buscar = ref.watch(buscarQualidadeArProvider);
  return buscar
      .acompanhar(ref.watch(localQualidadeArProvider).posicao)
      .map((resultado) => resultado.getOrThrow());
});
