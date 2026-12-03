import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/historico_envios_repository_impl.dart';
import '../../domain/entities/relato_enviado.dart';
import '../../domain/repositories/historico_envios_repository.dart';
import 'denuncia_providers.dart';
import 'fila_relatos_providers.dart';

final historicoEnviosRepositoryProvider = Provider<HistoricoEnviosRepository>(
  (ref) =>
      HistoricoEnviosRepositoryImpl(ref.watch(enviosLocalDataSourceProvider)),
);

final historicoEnviosProvider = FutureProvider.autoDispose<List<RelatoEnviado>>(
  (ref) async {
    // A fila é invalidada pelo EnviadorFila depois de processar os envios.
    // A consulta é independente do resultado da fila e funciona sem internet.
    ref.watch(filaRelatosProvider);
    final resultado = await ref
        .watch(historicoEnviosRepositoryProvider)
        .listar();
    return resultado.getOrThrow();
  },
);
