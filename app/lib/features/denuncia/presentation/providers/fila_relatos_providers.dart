import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../focos/data/datasources/focos_demonstracao_datasource.dart';
import '../../data/datasources/denuncia_remote_datasource.dart';
import '../../data/datasources/fila_relatos_local_datasource.dart';
import '../../data/repositories/envio_demonstracao_repository.dart';
import '../../data/repositories/envio_relatos_firebase_repository.dart';
import '../../data/repositories/fila_relatos_repository_impl.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/repositories/fila_relatos_repository.dart';
import '../../domain/usecases/fila_relatos.dart';
import 'denuncia_providers.dart';
import 'historico_envios_providers.dart';

// Fila de relatos sem internet (#29): fonte -> repositório -> caso de uso.

final filaRelatosLocalDataSourceProvider = Provider<FilaRelatosLocalDataSource>(
  (ref) => const SharedPreferencesFilaRelatosDataSource(),
);

final filaRelatosRepositoryProvider = Provider<FilaRelatosRepository>(
  (ref) =>
      FilaRelatosRepositoryImpl(ref.watch(filaRelatosLocalDataSourceProvider)),
);

/// Envio anônimo ao Firebase (#26). Nos testes, troque com
/// `overrideWithValue`.
final denunciaRemoteDataSourceProvider = Provider<DenunciaRemoteDataSource>(
  (ref) => FirestoreDenunciaDataSource(
    firestore: () => FirebaseFirestore.instance,
    auth: () => FirebaseAuth.instance,
  ),
);

/// Envio ao servidor: o Firestore (#26), ou o envio de mentira no modo de
/// demonstração. Fica `null` só quando um teste quer a fila sem servidor.
final envioRelatosRepositoryProvider = Provider<EnvioRelatosRepository?>((ref) {
  if (FocosDemonstracaoDataSource.ativa) {
    return const EnvioDemonstracaoRepository();
  }
  return EnvioRelatosFirebaseRepository(
    ref.watch(denunciaRemoteDataSourceProvider),
  );
});

/// Chame ao tocar em "Enviar relato" (#12).
final enfileirarRelatoProvider = Provider(
  (ref) => EnfileirarRelato(
    ref.watch(filaRelatosRepositoryProvider),
    ref.watch(enviosRepositoryProvider),
  ),
);

/// Relatos esperando envio, do mais antigo para o mais novo.
final filaRelatosProvider = FutureProvider<List<RelatoPendente>>((ref) async {
  final resultado = await ref.watch(filaRelatosRepositoryProvider).listar();
  return resultado.getOrThrow();
});

/// `true` quando o celular está ligado a alguma rede.
///
/// Estar numa rede não garante internet; por isso o envio também trata a
/// falha de rede e tenta de novo depois.
final conexaoProvider = StreamProvider<bool>((ref) async* {
  final conectividade = Connectivity();
  bool online(List<ConnectivityResult> tipos) =>
      tipos.any((tipo) => tipo != ConnectivityResult.none);
  yield online(await conectividade.checkConnectivity());
  yield* conectividade.onConnectivityChanged.map(online);
});

/// De quanto em quanto tempo a fila tenta de novo, mesmo sem mudar a rede.
const intervaloReenvio = Duration(minutes: 2);

/// Envia a fila quando a conexão volta, a cada [intervaloReenvio] e quando
/// alguém chama [EnviadorFila.enviarAgora].
///
/// O estado diz se um envio está em andamento.
final enviadorFilaProvider = NotifierProvider<EnviadorFila, bool>(
  EnviadorFila.new,
);

class EnviadorFila extends Notifier<bool> {
  Future<void> _fila = Future.value();

  @override
  bool build() {
    ref.listen(conexaoProvider, (anterior, atual) {
      if (atual.value == true && anterior?.value != true) enviarAgora();
    }, fireImmediately: true);
    final timer = Timer.periodic(intervaloReenvio, (_) => enviarAgora());
    ref.onDispose(timer.cancel);
    return false;
  }

  /// Um envio por vez, para dois gatilhos seguidos não mandarem o mesmo
  /// relato duas vezes.
  Future<void> enviarAgora() => _fila = _fila.then((_) => _enviar());

  /// Exclusão local na mesma fila de operações do envio (#84).
  Future<Result<void>> excluirLocalmente(IdentificadorRelato id) {
    final operacao = _fila.then((_) async {
      if (!ref.mounted) return const Failed<void>(UnexpectedFailure());
      try {
        final enviado = await ref.read(enviosRepositoryProvider).jaEnviado(id);
        if (enviado case Failed(:final failure)) return Failed<void>(failure);
        if (!ref.mounted) return const Failed<void>(UnexpectedFailure());

        final removido = await ref
            .read(filaRelatosRepositoryProvider)
            .remover(id);
        if (removido is Failed<void>) return removido;
        if (!ref.mounted) return const Failed<void>(UnexpectedFailure());

        // Se o envio terminou enquanto a pessoa confirmava a exclusão,
        // retira também o registro que acabou de entrar no histórico.
        if ((enviado as Success<bool>).value) {
          return await ref.read(historicoEnviosRepositoryProvider).excluir(id);
        }
        return const Success<void>(null);
      } catch (_) {
        return const Failed<void>(UnexpectedFailure());
      } finally {
        if (ref.mounted) {
          ref.invalidate(filaRelatosProvider);
          ref.invalidate(historicoEnviosProvider);
        }
      }
    });
    _fila = operacao.then<void>((_) {});
    return operacao;
  }

  Future<void> _enviar() async {
    if (!ref.mounted) return;
    final envio = ref.read(envioRelatosRepositoryProvider);
    if (envio == null || ref.read(conexaoProvider).value == false) return;

    state = true;
    await EnviarFila(
      ref.read(filaRelatosRepositoryProvider),
      envio,
      ref.read(enviosRepositoryProvider),
      historico: ref.read(historicoEnviosRepositoryProvider),
    )(const NoParams());
    if (!ref.mounted) return;
    state = false;
    ref.invalidate(filaRelatosProvider);
  }
}
