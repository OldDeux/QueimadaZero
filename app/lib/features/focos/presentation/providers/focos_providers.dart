import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/focos_repository_provisorio.dart';
import '../../domain/entities/foco.dart';
import '../../domain/repositories/focos_repository.dart';

/// Troque a implementação na issue #16 (API do INPE).
final focosRepositoryProvider = Provider<FocosRepository>(
  (ref) => const FocosRepositoryProvisorio(),
);

/// Focos de queimada ativos.
final focosAtivosProvider = FutureProvider<List<Foco>>((ref) async {
  final resultado = await ref
      .watch(focosRepositoryProvider)
      .listarFocosAtivos();
  return resultado.getOrThrow();
});
