import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/qualidade_ar/data/datasources/qualidade_ar_local_datasource.dart';
import 'package:queimada_zero/features/qualidade_ar/data/datasources/qualidade_ar_remote_datasource.dart';
import 'package:queimada_zero/features/qualidade_ar/data/models/qualidade_ar_model.dart';
import 'package:queimada_zero/features/qualidade_ar/data/repositories/qualidade_ar_repository_impl.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/entities/qualidade_ar.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/usecases/buscar_qualidade_ar.dart';

final _aracaju = Posicao(
  latitude: -10.9472,
  longitude: -37.0731,
  precisaoMetros: 10,
  horario: DateTime.utc(2026, 11, 24),
);

const _respostaOk = '''
{
  "latitude": -10.9,
  "longitude": -37.1,
  "current": {"time": "2026-11-24T17:00", "interval": 3600, "us_aqi": 78, "pm2_5": 24.5}
}
''';

QualidadeArRemoteDataSourceImpl _fonte(MockClientHandler handler) =>
    QualidadeArRemoteDataSourceImpl(
      MockClient(handler),
      timeout: const Duration(milliseconds: 50),
    );

class _FonteComErro implements QualidadeArRemoteDataSource {
  _FonteComErro(this.erro);

  final Object erro;

  @override
  Future<QualidadeArModel> buscar(Posicao posicao) async => throw erro;
}

/// Último dado guardado em memória. Com [falhar], ler e gravar dão erro.
class _CacheEmMemoria implements QualidadeArLocalDataSource {
  _CacheEmMemoria({this.salva, this.falhar = false});

  QualidadeArSalva? salva;
  bool falhar;

  @override
  Future<QualidadeArSalva?> lerUltima() async {
    if (falhar) throw const CacheException();
    return salva;
  }

  @override
  Future<void> salvar(QualidadeArSalva salva) async {
    if (falhar) throw const CacheException();
    this.salva = salva;
  }
}

/// Dado salvo em [latitude], medido às 15h.
QualidadeArSalva _salvaEm(double latitude) => QualidadeArSalva(
  latitude: latitude,
  longitude: -37.0731,
  qualidade: QualidadeAr(
    indice: 120,
    pm25: 44,
    atualizadoEm: DateTime.utc(2026, 11, 24, 15),
  ),
);

void main() {
  group('QualidadeArRemoteDataSource', () {
    test('lê o índice, o MP2.5 e o horário em UTC da Open-Meteo', () async {
      Uri? chamada;
      final fonte = _fonte((request) async {
        chamada = request.url;
        return http.Response(_respostaOk, 200);
      });

      final qualidade = await fonte.buscar(_aracaju);

      expect(qualidade.indice, 78);
      expect(qualidade.pm25, 24.5);
      expect(qualidade.atualizadoEm, DateTime.utc(2026, 11, 24, 17));
      expect(chamada!.host, 'air-quality-api.open-meteo.com');
      expect(chamada!.queryParameters['latitude'], '-10.9472');
      expect(chamada!.queryParameters['current'], 'us_aqi,pm2_5');
    });

    test('erro HTTP vira ServerException', () async {
      final fonte = _fonte((_) async => http.Response('erro', 503));

      expect(
        () => fonte.buscar(_aracaju),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'status', 503),
        ),
      );
    });

    test('resposta em formato inesperado vira ServerException', () async {
      final fonte = _fonte((_) async => http.Response('{"current": {}}', 200));

      expect(() => fonte.buscar(_aracaju), throwsA(isA<ServerException>()));
    });

    test('sem conexão vira NetworkException', () async {
      final fonte = _fonte((_) async => throw http.ClientException('offline'));

      expect(() => fonte.buscar(_aracaju), throwsA(isA<NetworkException>()));
    });

    test('demora acima do timeout vira NetworkException', () async {
      final fonte = _fonte((_) => Completer<http.Response>().future);

      expect(() => fonte.buscar(_aracaju), throwsA(isA<NetworkException>()));
    });
  });

  group('QualidadeArRepositoryImpl', () {
    test('offline-first emite cache e depois o valor atualizado', () async {
      final cache = _CacheEmMemoria(salva: _salvaEm(-10.95));
      final fonte = _fonte((_) async => http.Response(_respostaOk, 200));
      final dados = await BuscarQualidadeAr(
        QualidadeArRepositoryImpl(fonte, cache),
      ).acompanhar(_aracaju).toList();
      expect(dados.map((r) => r.getOrThrow().indice), [120, 78]);
      expect(dados.first.getOrThrow().atualizando, isTrue);
      expect(dados.last.getOrThrow().atualizando, isFalse);
      expect(cache.salva!.qualidade.indice, 78);
    });

    test('offline-first mantém o horário salvo quando a rede falha', () async {
      final dados = await BuscarQualidadeAr(
        QualidadeArRepositoryImpl(
          _FonteComErro(const NetworkException()),
          _CacheEmMemoria(salva: _salvaEm(-10.95)),
        ),
      ).acompanhar(_aracaju).toList();
      expect(dados, hasLength(2));
      expect(dados.first.getOrThrow().atualizando, isTrue);
      final salvo = dados.last.getOrThrow();
      expect(salvo.doCache, isTrue);
      expect(salvo.atualizando, isFalse);
      expect(salvo.atualizadoEm, DateTime.utc(2026, 11, 24, 15));
    });

    test('devolve a qualidade do ar da fonte', () async {
      final fonte = _fonte((_) async => http.Response(_respostaOk, 200));

      final cache = _CacheEmMemoria();

      final resultado = await QualidadeArRepositoryImpl(
        fonte,
        cache,
      ).buscarAtual(_aracaju);

      final qualidade = (resultado as Success<QualidadeAr>).value;
      expect(qualidade.indice, 78);
      expect(qualidade.doCache, isFalse);
      // E guarda no celular para quando a API falhar.
      expect(cache.salva!.qualidade.indice, 78);
      expect(cache.salva!.latitude, _aracaju.latitude);
    });

    test(
      'se não conseguir salvar, mostra o dado novo do mesmo jeito',
      () async {
        final fonte = _fonte((_) async => http.Response(_respostaOk, 200));

        final resultado = await QualidadeArRepositoryImpl(
          fonte,
          _CacheEmMemoria(falhar: true),
        ).buscarAtual(_aracaju);

        expect((resultado as Success<QualidadeAr>).value.indice, 78);
      },
    );

    test('sem internet, usa o último dado salvo perto dali', () async {
      final resultado = await QualidadeArRepositoryImpl(
        _FonteComErro(const NetworkException()),
        _CacheEmMemoria(salva: _salvaEm(-10.95)),
      ).buscarAtual(_aracaju);

      final qualidade = (resultado as Success<QualidadeAr>).value;
      expect(qualidade.indice, 120);
      expect(qualidade.atualizadoEm, DateTime.utc(2026, 11, 24, 15));
      expect(qualidade.doCache, isTrue);
    });

    test('o dado salvo longe (mais de 20 km) não serve', () async {
      // Uns 110 km ao norte.
      final resultado = await QualidadeArRepositoryImpl(
        _FonteComErro(const NetworkException()),
        _CacheEmMemoria(salva: _salvaEm(-9.95)),
      ).buscarAtual(_aracaju);

      expect((resultado as Failed<QualidadeAr>).failure, isA<NetworkFailure>());
    });

    test('se o cache também falhar, devolve a falha da API', () async {
      final resultado = await QualidadeArRepositoryImpl(
        _FonteComErro(const ServerException()),
        _CacheEmMemoria(falhar: true),
      ).buscarAtual(_aracaju);

      expect((resultado as Failed<QualidadeAr>).failure, isA<ServerFailure>());
    });

    test('sem nada salvo, converte as exceções em falhas', () async {
      Future<Failure> falhaDe(Object erro) async {
        final resultado = await QualidadeArRepositoryImpl(
          _FonteComErro(erro),
          _CacheEmMemoria(),
        ).buscarAtual(_aracaju);
        return (resultado as Failed<QualidadeAr>).failure;
      }

      expect(await falhaDe(const NetworkException()), isA<NetworkFailure>());
      expect(await falhaDe(const ServerException()), isA<ServerFailure>());
      expect(await falhaDe(StateError('x')), isA<UnexpectedFailure>());
    });
  });
}
