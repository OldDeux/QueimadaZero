import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../focos/presentation/providers/focos_providers.dart';
import '../../data/datasources/detalhes_envios_local_datasource.dart';
import '../../data/repositories/historico_envios_repository_impl.dart';
import '../../domain/entities/relato_enviado.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/entities/status_relato.dart';
import '../../domain/repositories/historico_envios_repository.dart';
import '../../domain/usecases/status_relatos.dart';
import 'denuncia_providers.dart';
import 'fila_relatos_providers.dart';
import 'relatos_providers.dart';

/// Posição, hora e descrição dos relatos enviados (#82). Nos testes, troque
/// com `overrideWithValue`.
final detalhesEnviosLocalDataSourceProvider =
    Provider<DetalhesEnviosLocalDataSource>(
      (ref) => const SharedPreferencesDetalhesEnviosDataSource(),
    );

final historicoEnviosRepositoryProvider = Provider<HistoricoEnviosRepository>(
  (ref) => HistoricoEnviosRepositoryImpl(
    ref.watch(enviosLocalDataSourceProvider),
    ref.watch(detalhesEnviosLocalDataSourceProvider),
  ),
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

/// Relato enviado com o status calculado agora (#82).
typedef RelatoComStatus = ({RelatoEnviado relato, StatusRelato status});

/// Os relatos enviados com o status de cada um, do mais novo para o mais
/// antigo.
///
/// Usa o agrupamento dos relatos (#24). Sem localização ou sem conseguir
/// ler o servidor, o agrupamento fica `null` e só vale o que já estava
/// confirmado e o prazo de 24 horas.
final relatosComStatusProvider =
    FutureProvider.autoDispose<List<RelatoComStatus>>((ref) async {
      final enviados = await ref.watch(historicoEnviosProvider.future);
      final agrupados = ref.watch(relatosAgrupadosProvider).value;
      final agora = ref.watch(agoraProvider)();
      final historico = ref.read(historicoEnviosRepositoryProvider);

      return [
        for (final relato in enviados)
          (
            relato: relato,
            status: _classificarEGuardar(relato, agrupados, agora, historico),
          ),
      ];
    });

/// Quando um relato é confirmado pela primeira vez, isso fica guardado, para
/// continuar confirmado depois que ele sair do agrupamento.
StatusRelato _classificarEGuardar(
  RelatoEnviado relato,
  RelatosAgrupados? agrupados,
  DateTime agora,
  HistoricoEnviosRepository historico,
) {
  final status = StatusRelatos.classificar(relato, agrupados, agora);
  if (status == StatusRelato.confirmado &&
      relato.detalhes != null &&
      relato.detalhes!.confirmadoEm == null) {
    unawaited(historico.marcarConfirmado(relato.id, agora));
  }
  return status;
}
