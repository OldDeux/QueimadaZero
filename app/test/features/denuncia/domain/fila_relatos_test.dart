import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/usecase/usecase.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/fila_relatos_local_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/envios_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/fila_relatos_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/fila_relatos.dart';

import '../fakes.dart';

late FilaEmMemoria _fila;
late EnviosEmMemoria _envios;
late EnvioFake _servidor;

FilaRelatosRepositoryImpl get _repositorioFila =>
    FilaRelatosRepositoryImpl(_fila);
EnviosRepositoryImpl get _repositorioEnvios => EnviosRepositoryImpl(_envios);

EnfileirarRelato get _enfileirar => EnfileirarRelato(
  _repositorioFila,
  _repositorioEnvios,
  agora: () => DateTime(2026, 12, 1, 15),
);

EnviarFila get _enviarFila =>
    EnviarFila(_repositorioFila, _servidor, _repositorioEnvios);

T _valor<T>(Result<T> resultado) => (resultado as Success<T>).value;

void main() {
  setUp(() {
    _fila = FilaEmMemoria();
    _envios = EnviosEmMemoria();
    _servidor = EnvioFake();
  });

  group('EnfileirarRelato', () {
    test('guarda foto, posição, descrição e hora no celular', () async {
      final resultado = await _enfileirar(
        NovoRelato(
          foto: fotoDeTeste(),
          latitude: -12.97,
          longitude: -38.51,
          descricao: '  Fumaça perto da escola  ',
        ),
      );

      expect(_valor(resultado), ResultadoEnfileirar.naFila);
      final salvo = _fila.fila.single;
      expect(salvo.id, IdentificadorRelato.daFoto(fotoDeTeste()));
      expect(salvo.latitude, -12.97);
      expect(salvo.descricao, 'Fumaça perto da escola');
      expect(salvo.criadoEm, DateTime(2026, 12, 1, 15));
    });

    test('descrição em branco fica sem descrição', () async {
      await _enfileirar(
        NovoRelato(
          foto: fotoDeTeste(),
          latitude: 0,
          longitude: 0,
          descricao: '   ',
        ),
      );

      expect(_fila.fila.single.descricao, isNull);
    });

    test('a mesma foto não entra duas vezes na fila', () async {
      final novo = NovoRelato(foto: fotoDeTeste(), latitude: 0, longitude: 0);
      await _enfileirar(novo);

      expect(_valor(await _enfileirar(novo)), ResultadoEnfileirar.jaNaFila);
      expect(_fila.fila, hasLength(1));
    });

    test('foto já enviada não volta para a fila', () async {
      await _repositorioEnvios.registrarEnvio(
        IdentificadorRelato.daFoto(fotoDeTeste()),
      );

      final resultado = await _enfileirar(
        NovoRelato(foto: fotoDeTeste(), latitude: 0, longitude: 0),
      );

      expect(_valor(resultado), ResultadoEnfileirar.jaEnviado);
      expect(_fila.fila, isEmpty);
    });

    test('com a fila cheia, avisa em vez de perder o relato', () async {
      for (var i = 0; i < FilaRelatosRepositoryImpl.limite; i++) {
        _fila.fila.add(relatoPendente([i]));
      }

      final resultado = await _enfileirar(
        NovoRelato(foto: fotoDeTeste([99]), latitude: 0, longitude: 0),
      );

      expect((resultado as Failed).failure, isA<FilaCheiaFailure>());
    });
  });

  group('EnviarFila', () {
    test('envia, registra e tira da fila', () async {
      _fila.fila.addAll([
        relatoPendente([1]),
        relatoPendente([2]),
      ]);

      final resumo = _valor(await _enviarFila(const NoParams()));

      expect(resumo.enviados, 2);
      expect(resumo.naFila, 0);
      expect(_fila.fila, isEmpty);
      expect(_servidor.enviados, hasLength(2));
      expect(_envios.envios, hasLength(2));
    });

    test('sem rede, para e guarda mais uma tentativa', () async {
      final primeiro = relatoPendente([1]);
      _fila.fila.addAll([
        primeiro,
        relatoPendente([2]),
      ]);
      _servidor.falhar[primeiro.id.valor] = const NetworkFailure();

      final resumo = _valor(await _enviarFila(const NoParams()));

      expect(resumo.enviados, 0);
      expect(resumo.naFila, 2);
      expect(_servidor.enviados, isEmpty);
      expect(_fila.fila.first.tentativas, 1);
    });

    test('ao reconectar, envia o que ficou na fila', () async {
      final relato = relatoPendente([1]);
      _fila.fila.add(relato);
      _servidor.falhar[relato.id.valor] = const NetworkFailure();
      await _enviarFila(const NoParams());

      _servidor.falhar.clear();
      final resumo = _valor(await _enviarFila(const NoParams()));

      expect(resumo.enviados, 1);
      expect(_fila.fila, isEmpty);
      expect(_servidor.enviados, [relato.id.valor]);
    });

    test('erro do servidor num relato não segura os outros', () async {
      final problema = relatoPendente([1]);
      _fila.fila.addAll([
        problema,
        relatoPendente([2]),
      ]);
      _servidor.falhar[problema.id.valor] = const ServerFailure();

      final resumo = _valor(await _enviarFila(const NoParams()));

      expect(resumo.enviados, 1);
      expect(resumo.naFila, 1);
      expect(_fila.fila.single.id, problema.id);
    });

    test('relato já enviado só sai da fila, sem duplicar', () async {
      final relato = relatoPendente([1]);
      _fila.fila.add(relato);
      await _repositorioEnvios.registrarEnvio(relato.id);

      await _enviarFila(const NoParams());

      expect(_servidor.enviados, isEmpty);
      expect(_fila.fila, isEmpty);
    });
  });

  test('a fila guardada volta igual, com a foto', () {
    final relato = relatoPendente([7, 8, 9], descricao: 'Perto da BR');

    final copia = SharedPreferencesFilaRelatosDataSource.deJson(
      jsonDecode(
        jsonEncode(SharedPreferencesFilaRelatosDataSource.paraJson(relato)),
      ) as Map<String, dynamic>,
    );

    expect(copia.id, relato.id);
    expect(copia.foto.bytes, [7, 8, 9]);
    expect(copia.criadoEm, relato.criadoEm);
    expect(copia.descricao, 'Perto da BR');
  });
}
