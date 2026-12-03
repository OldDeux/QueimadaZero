import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/fila_relatos_repository.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/meus_relatos_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/denuncia_providers.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/fila_relatos_providers.dart';

import '../../denuncia/fakes.dart';

Future<void> _abrir(
  WidgetTester tester, {
  FilaEmMemoria? fila,
  EnviosEmMemoria? envios,
  Stream<bool>? conexao,
  EnvioRelatosRepository? envio,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        filaRelatosLocalDataSourceProvider.overrideWithValue(
          fila ?? FilaEmMemoria(),
        ),
        enviosLocalDataSourceProvider.overrideWithValue(
          envios ?? EnviosEmMemoria(),
        ),
        conexaoProvider.overrideWith((ref) => conexao ?? Stream.value(false)),
        envioRelatosRepositoryProvider.overrideWithValue(envio),
      ],
      child: const MaterialApp(home: MeusRelatosPage()),
    ),
  );
  await tester.pumpAndSettle();
}

class _EnviosComFalha extends EnviosEmMemoria {
  bool falhar = true;

  @override
  Future<Map<String, DateTime>> lerEnvios() async {
    if (falhar) throw const CacheException();
    return super.lerEnvios();
  }
}

Finder _registro(String id) => find.byKey(ValueKey('enviado-$id'));

void main() {
  testWidgets('mostra estado vazio e explica os status', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _abrir(tester);

    expect(find.text('Nenhum relato cadastrado'), findsOneWidget);
    expect(find.text('Enviado'), findsOneWidget);
    expect(find.text('Na fila'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra os relatos que esperam envio (#29)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _abrir(
      tester,
      fila: FilaEmMemoria([
        relatoPendente([1], descricao: 'Fumaça na encosta'),
      ]),
    );

    expect(find.text('Esperando envio'), findsOneWidget);
    expect(find.textContaining('Fumaça na encosta'), findsOneWidget);
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
    // Sem o Firestore (#26), avisa que o envio ainda não existe.
    expect(
      find.textContaining('ainda está em desenvolvimento'),
      findsOneWidget,
    );
  });

  testWidgets('tela de relatos funciona em largura de celular', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _abrir(
      tester,
      fila: FilaEmMemoria([
        relatoPendente([1]),
      ]),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra envios locais em ordem mesmo offline', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final antigo = relatoPendente([1]).id.valor;
    final novo = relatoPendente([2]).id.valor;
    final envios = EnviosEmMemoria()
      ..envios = {
        antigo: DateTime(2026, 11, 30, 14),
        novo: DateTime(2026, 12, 1, 15),
      };

    await _abrir(tester, envios: envios);

    expect(find.text('Relatos enviados'), findsOneWidget);
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
    expect(_registro(antigo), findsOneWidget);
    expect(_registro(novo), findsOneWidget);
    expect(
      tester.getTopLeft(_registro(novo)).dy,
      lessThan(tester.getTopLeft(_registro(antigo)).dy),
    );
    expect(find.text('ID: ${novo.substring(0, 12)}…'), findsOneWidget);
  });

  testWidgets('não mostra um relato confirmado duas vezes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final enviado = relatoPendente([1], descricao: 'Já saiu da fila');
    final pendente = relatoPendente([2], descricao: 'Ainda na fila');
    final envios = EnviosEmMemoria()
      ..envios = {enviado.id.valor: DateTime(2026, 12, 1, 14)};

    await _abrir(
      tester,
      fila: FilaEmMemoria([enviado, pendente]),
      envios: envios,
    );

    expect(find.text('Esperando envio'), findsOneWidget);
    expect(find.textContaining('Ainda na fila'), findsOneWidget);
    expect(find.textContaining('Já saiu da fila'), findsNothing);
    expect(_registro(enviado.id.valor), findsOneWidget);
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
  });

  testWidgets('falha de leitura do histórico permite tentar novamente', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final id = relatoPendente([1]).id.valor;
    final envios = _EnviosComFalha()..envios = {id: DateTime(2026, 12, 1, 14)};

    await _abrir(tester, envios: envios);

    expect(
      find.text('Não foi possível ler o histórico de envios.'),
      findsOneWidget,
    );
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
    envios.falhar = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(_registro(id), findsOneWidget);
    expect(find.text('Tentar novamente'), findsNothing);
  });

  testWidgets('falha na fila não esconde o histórico de envios', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final id = relatoPendente([1]).id.valor;
    final envios = EnviosEmMemoria()..envios = {id: DateTime(2026, 12, 1, 14)};
    final fila = FilaEmMemoria()..falhar = true;

    await _abrir(tester, fila: fila, envios: envios);

    expect(
      find.text('Não foi possível ler os relatos na fila.'),
      findsOneWidget,
    );
    expect(_registro(id), findsOneWidget);
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
  });

  for (final sucesso in [true, false]) {
    testWidgets(
      sucesso
          ? 'atualiza o histórico quando a fila confirma o envio'
          : 'envio com falha continua na fila e não vira histórico',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(400, 950));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final relato = relatoPendente([1], descricao: 'Relato de teste');
        final fila = FilaEmMemoria([relato]);
        final envios = EnviosEmMemoria();
        final envio = EnvioFake();
        if (!sucesso) envio.falhar[relato.id.valor] = const NetworkFailure();
        final conexao = StreamController<bool>.broadcast();
        addTearDown(() async {
          await conexao.close();
        });

        await _abrir(
          tester,
          fila: fila,
          envios: envios,
          conexao: conexao.stream,
          envio: envio,
        );
        conexao.add(false);
        await tester.pumpAndSettle();
        expect(find.text('Esperando envio'), findsOneWidget);
        expect(_registro(relato.id.valor), findsNothing);

        conexao.add(true);
        await tester.pumpAndSettle();

        if (sucesso) {
          expect(fila.fila, isEmpty);
          expect(envios.envios.containsKey(relato.id.valor), isTrue);
          expect(_registro(relato.id.valor), findsOneWidget);
          expect(find.text('Esperando envio'), findsNothing);
        } else {
          expect(fila.fila.single.tentativas, 1);
          expect(envios.envios, isEmpty);
          expect(_registro(relato.id.valor), findsNothing);
          expect(find.text('Esperando envio'), findsOneWidget);
        }
      },
    );
  }
}
