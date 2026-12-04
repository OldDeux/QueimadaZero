import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../focos/data/datasources/focos_demonstracao_datasource.dart';
import '../../../focos/presentation/providers/focos_providers.dart';
import '../../data/repositories/relatos_demonstracao_repository.dart';
import '../../data/repositories/relatos_firebase_repository.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/repositories/relatos_repository.dart';
import '../../domain/usecases/agrupar_relatos.dart';
import 'fila_relatos_providers.dart';

/// Fonte dos relatos de todas as pessoas: as `ocorrencias` do Firestore
/// (#26), ou os relatos de exemplo no modo de demonstração.
///
/// Fica `null` só quando um teste quer a tela sem relatos. Com `null`, a
/// prioridade (#23) deixa os relatos fora da conta, em vez de contar zero
/// relatos para todos os focos.
final relatosRepositoryProvider = Provider<RelatosRepository?>((ref) {
  if (FocosDemonstracaoDataSource.ativa) {
    return const RelatosDemonstracaoRepository();
  }
  return RelatosFirebaseRepository(ref.watch(denunciaRemoteDataSourceProvider));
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

  // Acompanha também as emissões posteriores ao cache inicial (#18).
  final estado = ref.watch(focosAtivosProvider);
  final focos = estado.isLoading
      ? await ref.watch(focosAtivosProvider.future)
      : estado.requireValue;
  final resultado = await AgruparRelatos(repositorio)(
    AgruparRelatosParams(area: area, focos: focos?.focos ?? const []),
  );
  return switch (resultado) {
    Success(:final value) => value,
    Failed() => null,
  };
});
