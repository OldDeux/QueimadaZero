import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/entities/relato_pendente.dart';
import '../models/denuncia_model.dart';

/// Envia o relato ao Firebase e lê os relatos de todas as pessoas (#26).
abstract interface class DenunciaRemoteDataSource {
  /// Grava `denuncias/{hash}` e `ocorrencias/{hash}` no mesmo lote.
  ///
  /// Lança [NetworkException] sem conexão ou por demora, [ServerException]
  /// com `statusCode` 403 quando as regras recusam (por exemplo, o relato já
  /// existe) e [ServerException] nos outros erros do Firebase.
  Future<void> enviar(RelatoPendente relato);

  /// Se a ocorrência [id] já está no servidor.
  Future<bool> jaRecebida(IdentificadorRelato id);

  /// Ocorrências de todas as pessoas registradas a partir de [desde], das
  /// mais novas para as mais antigas. Lança as mesmas exceções de [enviar].
  Future<List<RelatoFumaca>> ocorrenciasDesde(DateTime desde);
}

/// [DenunciaRemoteDataSource] com o Firestore e o Auth anônimo.
///
/// O Firebase só é acessado no primeiro envio ou leitura. Assim, os testes
/// que não usam o servidor não dependem dele.
class FirestoreDenunciaDataSource implements DenunciaRemoteDataSource {
  FirestoreDenunciaDataSource({
    required this._firestore,
    required this._auth,
    this.limite = const Duration(seconds: 20),
  });

  final FirebaseFirestore Function() _firestore;
  final FirebaseAuth Function() _auth;

  /// Tempo máximo de um envio. Depois disso, o relato volta para a fila
  /// (#29) e sai na próxima tentativa.
  final Duration limite;

  @override
  Future<void> enviar(RelatoPendente relato) => _tentar(() async {
    await _garantirSessao();
    final banco = _firestore();
    final id = relato.id.valor;
    final lote = banco.batch()
      ..set(
        banco.collection(DenunciaModel.colecaoDenuncias).doc(id),
        DenunciaModel.denuncia(relato),
      )
      ..set(
        banco.collection(DenunciaModel.colecaoOcorrencias).doc(id),
        DenunciaModel.ocorrencia(relato),
      );
    await lote.commit().timeout(limite);
  });

  @override
  Future<bool> jaRecebida(IdentificadorRelato id) => _tentar(() async {
    await _garantirSessao();
    final documento = await _firestore()
        .collection(DenunciaModel.colecaoOcorrencias)
        .doc(id.valor)
        .get(const GetOptions(source: Source.server))
        .timeout(limite);
    return documento.exists;
  });

  /// Quantas ocorrências uma leitura traz no máximo, para não gastar a cota
  /// de leituras do plano Spark.
  static const limiteOcorrencias = 500;

  @override
  Future<List<RelatoFumaca>> ocorrenciasDesde(DateTime desde) =>
      _tentar(() async {
        await _garantirSessao();
        final consulta = await _firestore()
            .collection(DenunciaModel.colecaoOcorrencias)
            .where(
              'registradaEm',
              isGreaterThanOrEqualTo: Timestamp.fromDate(desde),
            )
            .orderBy('registradaEm', descending: true)
            .limit(limiteOcorrencias)
            .get(const GetOptions(source: Source.server))
            .timeout(limite);
        return [
          for (final documento in consulta.docs)
            ?DenunciaModel.relatoDaOcorrencia(documento.id, documento.data()),
        ];
      });

  /// As regras só aceitam uma sessão anônima. Ela identifica o aparelho para
  /// o Firebase, mas o UID não vai em nenhum documento.
  Future<void> _garantirSessao() async {
    final auth = _auth();
    if (auth.currentUser != null) return;
    await auth.signInAnonymously().timeout(limite);
  }

  Future<T> _tentar<T>(Future<T> Function() acao) async {
    try {
      return await acao();
    } on TimeoutException {
      throw const NetworkException('O servidor demorou demais para responder.');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') throw const NetworkException();
      throw const ServerException('Não foi possível iniciar a sessão anônima.');
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'unavailable' || 'deadline-exceeded' => const NetworkException(),
        'permission-denied' => const ServerException(
          'O servidor recusou o relato.',
          403,
        ),
        _ => const ServerException('O servidor não aceitou o relato agora.'),
      };
    }
  }
}
