import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/usecase/usecase.dart';
import 'package:queimada_zero/features/usuario/data/repositories/usuario_repository_impl.dart';
import 'package:queimada_zero/features/usuario/domain/entities/usuario.dart';
import 'package:queimada_zero/features/usuario/domain/usecases/buscar_usuario.dart';
import 'package:queimada_zero/features/usuario/domain/usecases/entrar.dart';
import 'package:queimada_zero/features/usuario/domain/usecases/sair.dart';

import '../fakes.dart';

void main() {
  late UsuarioEmMemoria local;
  late UsuarioRepositoryImpl repositorio;

  setUp(() {
    local = UsuarioEmMemoria();
    repositorio = UsuarioRepositoryImpl(local);
  });

  group('nome obrigatório', () {
    const erros = {
      '': 'Digite seu nome para entrar.',
      '   ': 'Digite seu nome para entrar.',
      '123': 'O nome precisa ter letras.',
      'M': 'O nome precisa ter pelo menos 2 letras.',
    };
    erros.forEach((nome, mensagem) {
      test('"$nome" não entra e não salva nada', () async {
        final resultado = await Entrar(repositorio)(nome);

        expect(resultado, isA<Failed<Usuario>>());
        final falha = (resultado as Failed<Usuario>).failure;
        expect(falha, isA<NomeInvalidoFailure>());
        expect(falha.message, mensagem);
        expect(local.nome, isNull);
      });
    });

    test('nome com mais de 40 letras não entra', () async {
      final resultado = await Entrar(repositorio)('a' * 41);
      expect(resultado, isA<Failed<Usuario>>());
    });

    test('aceita acento, como "Maíra" e "João"', () {
      expect(Usuario.validarNome('Maíra'), isNull);
      expect(Usuario.validarNome('Jo'), isNull);
      expect(Usuario.validarNome('João da Silva'), isNull);
    });
  });

  test('salva o nome sem os espaços sobrando', () async {
    final resultado = await Entrar(repositorio)('  Maíra   Ribeiro ');

    expect(resultado, isA<Success<Usuario>>());
    expect((resultado as Success<Usuario>).value.nome, 'Maíra Ribeiro');
    expect(local.nome, 'Maíra Ribeiro');
  });

  test('busca quem já entrou, ou null se ninguém entrou', () async {
    final buscar = BuscarUsuario(repositorio);
    expect((await buscar(const NoParams())).getOrThrow(), isNull);

    local.nome = 'Maíra';
    expect((await buscar(const NoParams())).getOrThrow()?.nome, 'Maíra');
  });

  test('sair apaga o nome', () async {
    local.nome = 'Maíra';
    await Sair(repositorio)(const NoParams());
    expect(local.nome, isNull);
  });

  test('erro no celular vira CacheFailure com a mensagem', () async {
    local.falhar = true;

    final resultado = await Entrar(repositorio)('Maíra');

    expect(resultado, isA<Failed<Usuario>>());
    final falha = (resultado as Failed<Usuario>).failure;
    expect(falha, isA<CacheFailure>());
    expect(falha.message, 'Não foi possível salvar seu nome.');
  });
}
