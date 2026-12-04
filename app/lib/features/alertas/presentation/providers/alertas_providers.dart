import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../focos/presentation/providers/focos_providers.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../data/datasources/alertas_local_datasource.dart';
import '../../data/repositories/alertas_repository_impl.dart';
import '../../domain/entities/alerta_proximidade.dart';
import '../../domain/entities/preferencias_alerta.dart';
import '../../domain/repositories/alertas_repository.dart';
import '../../domain/usecases/marcar_alerta_visto.dart';
import '../../domain/usecases/verificar_proximidade.dart';

// Injeção de dependências. Nos testes, troque a fonte de dados com
// `overrideWithValue`.

final alertasLocalDataSourceProvider = Provider<AlertasLocalDataSource>(
  (ref) => const SharedPreferencesAlertasDataSource(),
);

final alertasRepositoryProvider = Provider<AlertasRepository>(
  (ref) => AlertasRepositoryImpl(ref.watch(alertasLocalDataSourceProvider)),
);

final verificarProximidadeProvider = Provider(
  (ref) => VerificarProximidade(ref.watch(alertasRepositoryProvider)),
);

final marcarAlertaVistoProvider = Provider(
  (ref) => MarcarAlertaVisto(ref.watch(alertasRepositoryProvider)),
);

// Estado das telas.

/// Alertas recebidos, do mais novo para o mais antigo. Serve também ao
/// histórico da tela de alertas (#14).
final alertasProvider = FutureProvider<List<AlertaProximidade>>((ref) async {
  final resultado = await ref.watch(alertasRepositoryProvider).listarAlertas();
  return resultado.getOrThrow();
});

/// Som e vibração dos alertas.
final preferenciasAlertaProvider =
    AsyncNotifierProvider<PreferenciasAlertaNotifier, PreferenciasAlerta>(
      PreferenciasAlertaNotifier.new,
    );

class PreferenciasAlertaNotifier extends AsyncNotifier<PreferenciasAlerta> {
  @override
  Future<PreferenciasAlerta> build() async {
    final resultado = await ref
        .read(alertasRepositoryProvider)
        .lerPreferencias();
    return resultado.getOrThrow();
  }

  Future<Result<void>> alterar(PreferenciasAlerta novas) async {
    final anteriores = state;
    state = AsyncData(novas);
    final resultado = await ref
        .read(alertasRepositoryProvider)
        .salvarPreferencias(novas);
    if (resultado is Failed) state = anteriores;
    return resultado;
  }
}

/// Acompanha a posição e os focos e avisa quando surge um foco perto.
///
/// O estado é o alerta novo mais importante (#23), ou `null` enquanto não
/// houver.
/// Com a localização desligada (#20), a posição fica `null` e nada é
/// verificado.
final monitorProximidadeProvider =
    NotifierProvider<MonitorProximidade, AlertaProximidade?>(
      MonitorProximidade.new,
    );

class MonitorProximidade extends Notifier<AlertaProximidade?> {
  /// Faz uma verificação por vez, na ordem em que as mudanças chegam, para
  /// duas posições seguidas não gerarem o mesmo alerta duas vezes.
  Future<void> _fila = Future.value();

  @override
  AlertaProximidade? build() {
    ref.listen(posicaoProvider, (_, _) => _agendar(), fireImmediately: true);
    ref.listen(focosAtivosProvider, (_, _) => _agendar());
    return null;
  }

  void _agendar() => _fila = _fila.then((_) => _verificar());

  Future<void> _verificar() async {
    if (!ref.mounted) return;
    final posicao = ref.read(posicaoProvider).value;
    final estado = ref.read(focosAtivosProvider);
    final ativos = estado.value;
    // Aguarda a consulta terminar antes de disparar alertas novos.
    if (estado.isLoading || ativos == null || ativos.atualizando) return;
    final focos = ativos.focos;
    if (posicao == null || focos.isEmpty) return;

    final resultado = await ref.read(verificarProximidadeProvider)(
      VerificarProximidadeParams(
        posicao: posicao,
        focos: focos,
        contexto: ref.read(contextoPrioridadeProvider),
        fumaca: ref.read(fumacaEstimadaProvider),
      ),
    );
    if (!ref.mounted) return;
    if (resultado case Success(value: [final maisImportante, ...])) {
      ref.invalidate(alertasProvider);
      state = maisImportante;
    }
  }
}
