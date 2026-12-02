import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../focos/data/datasources/focos_demonstracao_datasource.dart';
import '../../../focos/presentation/providers/focos_providers.dart';
import '../../data/repositories/relatos_demonstracao_repository.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/repositories/relatos_repository.dart';
import '../../domain/usecases/agrupar_relatos.dart';

/// Fonte dos relatos de todas as pessoas, ou `null` enquanto não existe.
///
/// A fonte real é o Firestore (#26). Até lá, só o modo de demonstração tem
/// relatos. Com `null`, a prioridade (#23) deixa os relatos fora da conta,
/// em vez de contar zero relatos para todos os focos.
final relatosRepositoryProvider = Provider<RelatosRepository?>((ref) {
  if (FocosDemonstracaoDataSource.ativa) {
    return const RelatosDemonstracaoRepository();
  }
  return null;
});

/// Relatos agrupados em volta da pessoa (#24), ou `null` sem localização ou
/// sem fonte de relatos.
///
/// Se a leitura dos relatos falhar, devolve `null` também: os focos do INPE
/// continuam aparecendo, só sem a contagem de relatos.
final relatosAgrupadosProvider = FutureProvider<RelatosAgrupados?>((ref) async {
  final repositorio = ref.watch(relatosRepositoryProvider);
  final area = ref.watch(areaBuscaProvider);
  if (repositorio == null || area == null) return null;

  final focos = await ref.watch(focosAtivosProvider.future);
  final resultado = await AgruparRelatos(repositorio)(
    AgruparRelatosParams(area: area, focos: focos?.focos ?? const []),
  );
  return switch (resultado) {
    Success(:final value) => value,
    Failed() => null,
  };
});
