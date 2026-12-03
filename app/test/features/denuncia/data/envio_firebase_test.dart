import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/usecase/usecase.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/denuncia_remote_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/models/denuncia_model.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/envio_relatos_firebase_repository.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/envios_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/fila_relatos_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_pendente.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/fila_relatos.dart';

import '../fakes.dart';

/// Firebase de mentira: guarda o que foi enviado ou lança [erro].
class _RemotoFalso implements DenunciaRemoteDataSource {
  _RemotoFalso({this.erro, this.recebida = false, this.erroNaConsulta});

  Object? erro;
  bool recebida;
  Object? erroNaConsulta;
  final enviados = <RelatoPendente>[];

  @override
  Future<void> enviar(RelatoPendente relato) async {
    if (erro case final erro?) throw erro;
    enviados.add(relato);
  }

  @override
  Future<bool> jaRecebida(IdentificadorRelato id) async {
    if (erroNaConsulta case final erro?) throw erro;
    return recebida;
  }

  @override
  Future<List<RelatoFumaca>> ocorrenciasDesde(DateTime desde) async => [];
}

void main() {
  group('documentos no formato das regras (firestore.rules)', () {
    final relato = relatoPendente(
      [10, 20, 30],
      criadoEm: DateTime.utc(2026, 12, 3, 14, 30),
      descricao: '  Fumaça perto da escola  ',
    );

    test('a denúncia leva só os campos que as regras aceitam, sem UID', () {
      final denuncia = DenunciaModel.denuncia(relato);

      expect(denuncia.keys.toSet(), {
        'hash',
        'localizacao',
        'registradaEm',
        'recebidaEm',
        'descricao',
        'foto',
      });
      expect(
        denuncia.keys.any((c) => c.toLowerCase().contains('uid')),
        isFalse,
      );
      expect(denuncia['recebidaEm'], isA<FieldValue>());
      expect(denuncia['descricao'], 'Fumaça perto da escola');
    });

    test('o hash é o SHA-256 da foto, igual ao que as regras calculam', () {
      final denuncia = DenunciaModel.denuncia(relato);
      final foto = (denuncia['foto']! as Blob).bytes;

      expect(foto, relato.foto.bytes);
      expect(denuncia['hash'], sha256.convert(foto).toString());
      expect(denuncia['hash'], matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(denuncia['hash'], relato.id.valor);
    });

    test('localização e horário vão nos tipos do Firestore', () {
      final denuncia = DenunciaModel.denuncia(relato);

      expect(denuncia['localizacao'], const GeoPoint(-12.97111, -38.51083));
      expect(
        denuncia['registradaEm'],
        Timestamp.fromDate(DateTime.utc(2026, 12, 3, 14, 30)),
      );
    });

    test('a ocorrência repete só hash, localização e horário', () {
      final denuncia = DenunciaModel.denuncia(relato);
      final ocorrencia = DenunciaModel.ocorrencia(relato);

      expect(ocorrencia.keys.toSet(), {'hash', 'localizacao', 'registradaEm'});
      for (final campo in ocorrencia.keys) {
        expect(ocorrencia[campo], denuncia[campo], reason: campo);
      }
    });

    test('sem descrição, o campo não vai; com mais de 200, é cortado', () {
      expect(
        DenunciaModel.denuncia(relatoPendente([1], descricao: '   ')),
        isNot(contains('descricao')),
      );
      final longa = DenunciaModel.denuncia(
        relatoPendente([1], descricao: 'a' * 250),
      );
      expect((longa['descricao']! as String).length, 200);
    });
  });

  group('EnvioRelatosFirebaseRepository', () {
    final relato = relatoPendente([1, 2, 3]);

    test('envia o relato', () async {
      final remoto = _RemotoFalso();

      final resultado = await EnvioRelatosFirebaseRepository(remoto)
          .enviar(relato);

      expect(resultado, isA<Success<void>>());
      expect(remoto.enviados.single.id, relato.id);
    });

    test(
      'sem conexão devolve NetworkFailure, para a fila tentar depois',
      () async {
        final resultado = await EnvioRelatosFirebaseRepository(
          _RemotoFalso(erro: const NetworkException()),
        ).enviar(relato);

        expect((resultado as Failed).failure, isA<NetworkFailure>());
      },
    );

    test('recusado porque já estava no servidor conta como enviado', () async {
      final resultado = await EnvioRelatosFirebaseRepository(
        _RemotoFalso(
          erro: const ServerException('recusado', 403),
          recebida: true,
        ),
      ).enviar(relato);

      expect(resultado, isA<Success<void>>());
    });

    test('recusado por outro motivo devolve ServerFailure', () async {
      Future<Failure> falhaDe(_RemotoFalso remoto) async {
        final resultado = await EnvioRelatosFirebaseRepository(remoto)
            .enviar(relato);
        return (resultado as Failed).failure;
      }

      expect(
        await falhaDe(_RemotoFalso(erro: const ServerException('x', 403))),
        isA<ServerFailure>(),
      );
      expect(
        await falhaDe(
          _RemotoFalso(
            erro: const ServerException('x', 403),
            erroNaConsulta: const NetworkException(),
          ),
        ),
        isA<ServerFailure>(),
      );
      expect(
        await falhaDe(_RemotoFalso(erro: StateError('x'))),
        isA<UnexpectedFailure>(),
      );
    });

    test('a fila (#29) envia pelo Firebase e registra o envio (#28)', () async {
      final remoto = _RemotoFalso();
      final fila = FilaEmMemoria([
        relato,
        relatoPendente([4, 5, 6]),
      ]);
      final envios = EnviosEmMemoria();

      final resultado = await EnviarFila(
        FilaRelatosRepositoryImpl(fila),
        EnvioRelatosFirebaseRepository(remoto),
        EnviosRepositoryImpl(envios),
      )(const NoParams());

      final resumo = (resultado as Success<ResumoEnvio>).value;
      expect(resumo.enviados, 2);
      expect(resumo.naFila, 0);
      expect(remoto.enviados, hasLength(2));
      expect(envios.envios.keys, contains(relato.id.valor));
      expect(fila.fila, isEmpty);
    });
  });
}
