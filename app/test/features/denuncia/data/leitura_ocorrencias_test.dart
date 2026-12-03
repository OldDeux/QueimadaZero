import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/denuncia_remote_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/models/denuncia_model.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/relatos_firebase_repository.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_pendente.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/agrupar_relatos.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';

import '../fakes.dart';

final _agora = DateTime.utc(2026, 12, 3, 15);

/// Área de 30 km em volta de Salvador.
const _area = AreaBusca(latitude: -12.97, longitude: -38.51);

RelatoFumaca _relato(String id, double lat, double lng, {int horas = 1}) =>
    RelatoFumaca(
      id: id,
      latitude: lat,
      longitude: lng,
      enviadoEm: _agora.subtract(Duration(hours: horas)),
    );

/// `ocorrencias` de mentira. Guarda o `desde` pedido.
class _OcorrenciasFalsas implements DenunciaRemoteDataSource {
  _OcorrenciasFalsas(this.ocorrencias, {this.erro});

  final List<RelatoFumaca> ocorrencias;
  final Object? erro;
  DateTime? desdePedido;

  @override
  Future<List<RelatoFumaca>> ocorrenciasDesde(DateTime desde) async {
    desdePedido = desde;
    if (erro case final erro?) throw erro;
    return ocorrencias;
  }

  @override
  Future<void> enviar(RelatoPendente relato) async {}

  @override
  Future<bool> jaRecebida(IdentificadorRelato id) async => false;
}

void main() {
  group('leitura de uma ocorrência', () {
    test('lê a localização e o horário do documento', () {
      final relato = DenunciaModel.relatoDaOcorrencia('abc', {
        'hash': 'abc',
        'localizacao': const GeoPoint(-12.9, -38.4),
        'registradaEm': Timestamp.fromDate(_agora),
      });

      expect(relato!.id, 'abc');
      expect(relato.latitude, -12.9);
      expect(relato.longitude, -38.4);
      expect(relato.enviadoEm.isAtSameMomentAs(_agora), isTrue);
    });

    test('documento fora do formato é ignorado', () {
      expect(
        DenunciaModel.relatoDaOcorrencia('abc', {'localizacao': 'aqui'}),
        isNull,
      );
    });

    test('a ocorrência gravada no envio volta igual na leitura', () {
      final enviado = relatoPendente([7, 8, 9], criadoEm: _agora);

      final lido = DenunciaModel.relatoDaOcorrencia(
        enviado.id.valor,
        DenunciaModel.ocorrencia(enviado),
      );

      expect(lido!.id, enviado.id.valor);
      expect(lido.latitude, enviado.latitude);
      expect(lido.longitude, enviado.longitude);
      expect(lido.enviadoEm.isAtSameMomentAs(_agora), isTrue);
    });
  });

  group('RelatosFirebaseRepository', () {
    test('pede as últimas 24 horas e deixa só os relatos da área', () async {
      final remoto = _OcorrenciasFalsas([
        _relato('perto', -12.95, -38.50),
        _relato('dentro', -12.75, -38.51), // uns 25 km ao norte
        _relato('longe', -10.95, -37.07), // Aracaju
      ]);

      final resultado = await RelatosFirebaseRepository(
        remoto,
        agora: () => _agora,
      ).listarRelatos(_area);

      final ids = (resultado as Success<List<RelatoFumaca>>).value.map(
        (r) => r.id,
      );
      expect(ids, ['perto', 'dentro']);
      expect(remoto.desdePedido, _agora.subtract(AgruparRelatos.janelaAtiva));
    });

    test('sem conexão ou com erro do servidor, devolve a falha', () async {
      Future<Failure> falhaDe(Object erro) async {
        final resultado = await RelatosFirebaseRepository(
          _OcorrenciasFalsas(const [], erro: erro),
        ).listarRelatos(_area);
        return (resultado as Failed).failure;
      }

      expect(await falhaDe(const NetworkException()), isA<NetworkFailure>());
      expect(await falhaDe(const ServerException()), isA<ServerFailure>());
      expect(await falhaDe(StateError('x')), isA<UnexpectedFailure>());
    });

    test('os relatos reais entram no agrupamento (#24)', () async {
      final repositorio = RelatosFirebaseRepository(
        _OcorrenciasFalsas([
          _relato('a', -12.950, -38.505, horas: 3),
          _relato('b', -12.946, -38.513, horas: 2),
          _relato('c', -12.900, -38.400),
        ]),
        agora: () => _agora,
      );

      final resultado = await AgruparRelatos(repositorio, agora: () => _agora)(
        const AgruparRelatosParams(area: _area, focos: []),
      );

      final grupos = (resultado as Success<RelatosAgrupados>).value.grupos;
      expect(grupos.map((g) => g.quantidade), [2, 1]);
    });
  });
}
