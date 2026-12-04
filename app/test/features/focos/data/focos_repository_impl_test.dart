import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/focos/data/datasources/focos_local_datasource.dart';
import 'package:queimada_zero/features/focos/data/repositories/focos_repository_impl.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/entities/vento.dart';
import 'package:queimada_zero/features/focos/domain/usecases/listar_focos_ativos.dart';

import '../fakes.dart';

late RemotoFake _remoto;
late LocalFake _local;

FocosRepositoryImpl _repositorio() =>
    FocosRepositoryImpl(_remoto, _local, agora: () => agoraDeTeste);

FocosAtivos _valor(Result<FocosAtivos> resultado) =>
    (resultado as Success<FocosAtivos>).value;

class _RemotoPendente extends RemotoFake {
  final resposta = Completer<List<Foco>>();

  @override
  Future<List<Foco>> buscarFocos(AreaBusca area) => resposta.future;
}

void main() {
  setUp(() {
    _remoto = RemotoFake();
    _local = LocalFake();
  });

  test('offline-first mostra focos salvos antes de terminar a rede', () async {
    final remoto = _RemotoPendente();
    _local.salva = FocosSalvos(
      area: areaDeTeste,
      focos: FocosAtivos(
        focos: [focoDeTeste(id: 'salvo')],
        atualizadoEm: agoraDeTeste.subtract(const Duration(hours: 1)),
      ),
    );
    final repo = FocosRepositoryImpl(remoto, _local, agora: () => agoraDeTeste);
    final dados = StreamIterator(
      ListarFocosAtivos(repo).acompanhar(areaDeTeste),
    );
    addTearDown(dados.cancel);

    expect(await dados.moveNext(), isTrue);
    final salvo = dados.current.getOrThrow();
    expect(salvo.focos.single.id, 'salvo');
    expect(salvo.doCache, isTrue);
    expect(salvo.atualizando, isTrue);
    expect(remoto.resposta.isCompleted, isFalse);

    final proximo = dados.moveNext();
    remoto.resposta.complete([focoDeTeste(id: 'novo')]);
    expect(await proximo, isTrue);
    final novo = dados.current.getOrThrow();
    expect(novo.focos.single.id, 'novo');
    expect(novo.atualizando, isFalse);
    expect(novo.doCache, isFalse);
    expect(_local.salva!.focos.focos.single.id, 'novo');
    expect(await dados.moveNext(), isFalse);
  });

  test(
    'offline-first ignora cache distante e conserva a falha da rede',
    () async {
      _local.salva = FocosSalvos(
        area: areaDeTeste,
        focos: FocosAtivos(focos: [focoDeTeste()], atualizadoEm: agoraDeTeste),
      );
      _remoto.erro = const NetworkException();
      const distante = AreaBusca(latitude: -12.25, longitude: -38.95);
      final dados = await ListarFocosAtivos(_repositorio())
          .acompanhar(distante)
          .toList();
      expect(dados, hasLength(1));
      expect(dados.single, isA<Failed<FocosAtivos>>());
    },
  );

  test('fica só com os focos ativos dentro do raio', () async {
    _remoto.focos = [
      focoDeTeste(id: 'perto'),
      focoDeTeste(id: 'antigo', idade: const Duration(hours: 30)),
      // Dentro do retângulo pedido ao INPE, mas fora do círculo de 30 km.
      focoDeTeste(id: 'canto', latitude: -13.2, longitude: -38.75),
    ];

    final focos = _valor(await _repositorio().listarFocosAtivos(areaDeTeste));

    expect(focos.focos.map((f) => f.id), ['perto']);
    expect(focos.atualizadoEm, agoraDeTeste);
    expect(focos.doCache, isFalse);
  });

  test('salva a busca para usar quando o INPE falhar', () async {
    _remoto.focos = [focoDeTeste()];

    await _repositorio().listarFocosAtivos(areaDeTeste);

    expect(_local.salva?.area, areaDeTeste);
    expect(_local.salva?.focos.focos.single.id, 'foco');
  });

  test('sem rede, usa a última busca salva da mesma região', () async {
    _local.salva = FocosSalvos(
      area: areaDeTeste,
      focos: FocosAtivos(
        focos: [focoDeTeste()],
        atualizadoEm: DateTime.utc(2026, 11, 30, 14),
      ),
    );
    _remoto.erro = const NetworkException();
    // A cerca de 5,5 km da área salva.
    const vizinha = AreaBusca(latitude: -13, longitude: -38.5);

    final focos = _valor(await _repositorio().listarFocosAtivos(vizinha));

    expect(focos.doCache, isTrue);
    expect(focos.atualizadoEm, DateTime.utc(2026, 11, 30, 14));
    expect(focos.focos.single.id, 'foco');
  });

  test('não usa o cache de outra cidade', () async {
    _local.salva = FocosSalvos(
      area: areaDeTeste,
      focos: FocosAtivos(focos: [focoDeTeste()], atualizadoEm: agoraDeTeste),
    );
    _remoto.erro = const NetworkException();
    const feiraDeSantana = AreaBusca(latitude: -12.25, longitude: -38.95);

    final resultado = await _repositorio().listarFocosAtivos(feiraDeSantana);

    expect((resultado as Failed).failure, isA<NetworkFailure>());
  });

  test('sem cache, a falta de rede vira NetworkFailure', () async {
    _remoto.erro = const NetworkException();

    final resultado = await _repositorio().listarFocosAtivos(areaDeTeste);

    expect((resultado as Failed).failure, isA<NetworkFailure>());
  });

  test('erro do INPE vira ServerFailure', () async {
    _remoto.erro = const ServerException('O INPE respondeu com erro 500.');

    final resultado = await _repositorio().listarFocosAtivos(areaDeTeste);

    final falha = (resultado as Failed).failure;
    expect(falha, isA<ServerFailure>());
    expect(falha.message, 'O INPE respondeu com erro 500.');
  });

  test('uma falha no cache não esconde os focos novos', () async {
    _remoto.focos = [focoDeTeste()];
    _local.falhar = true;

    final focos = _valor(await _repositorio().listarFocosAtivos(areaDeTeste));

    expect(focos.focos, hasLength(1));
  });

  group('vento (#25)', () {
    const vento = Vento(velocidadeKmh: 12, direcaoGraus: 45);

    FocosRepositoryImpl comVento(VentoFake fonte) => FocosRepositoryImpl(
      _remoto,
      _local,
      vento: fonte,
      agora: () => agoraDeTeste,
    );

    test('busca o vento junto e o guarda com os focos', () async {
      _remoto.focos = [focoDeTeste()];

      final focos = _valor(
        await comVento(VentoFake(vento: vento)).listarFocosAtivos(areaDeTeste),
      );

      expect(focos.vento, same(vento));
      expect(_local.salva?.focos.vento, same(vento));
    });

    test('sem o vento, os focos aparecem do mesmo jeito', () async {
      _remoto.focos = [focoDeTeste()];

      final focos = _valor(
        await comVento(VentoFake(erro: const NetworkException()))
            .listarFocosAtivos(areaDeTeste),
      );

      expect(focos.focos, hasLength(1));
      expect(focos.vento, isNull);
    });

    test('com o INPE fora do ar, devolve o vento salvo', () async {
      _local.salva = FocosSalvos(
        area: areaDeTeste,
        focos: FocosAtivos(
          focos: [focoDeTeste()],
          atualizadoEm: agoraDeTeste,
          vento: vento,
        ),
      );
      _remoto.erro = const NetworkException();

      final focos = _valor(
        await comVento(VentoFake(vento: vento)).listarFocosAtivos(areaDeTeste),
      );

      expect(focos.doCache, isTrue);
      expect(focos.vento, same(vento));
    });
  });
}
