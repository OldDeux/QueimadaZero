import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_enviado.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_pendente.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/fila_relatos_repository.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/meus_relatos_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/denuncia_providers.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/fila_relatos_providers.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/historico_envios_providers.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/relatos_providers.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';

import '../../denuncia/fakes.dart';

Future<void> _abrir(
  WidgetTester tester, {
  FilaEmMemoria? fila,
  EnviosEmMemoria? envios,
  Stream<bool>? conexao,
  EnvioRelatosRepository? envio,
  DetalhesEmMemoria? detalhes,
  RelatosAgrupados? agrupados,
  DateTime? agora,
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
        detalhesEnviosLocalDataSourceProvider.overrideWithValue(
          detalhes ?? DetalhesEmMemoria(),
        ),
        relatosAgrupadosProvider.overrideWith((ref) async => agrupados),
        if (agora != null) agoraProvider.overrideWithValue(() => agora),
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
    expect(find.text('Como funciona a confirmação'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra os relatos que esperam envio (#29)', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await _abrir(
      tester,
      fila: FilaEmMemoria([
        relatoPendente([1], descricao: 'Fumaca na encosta'),
      ]),
      envio: EnvioFake(),
    );

    expect(find.text('Esperando envio'), findsOneWidget);
    expect(find.textContaining('Fumaca na encosta'), findsOneWidget);
    expect(find.text('Nenhum relato cadastrado'), findsNothing);
    expect(
      find.text('Saem sozinhos quando a internet voltar.'),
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
    // Sem detalhes guardados, mostra o protocolo pela hora do envio.
    expect(
      find.textContaining(
        IdentificadorRelato(novo).protocolo(DateTime(2026, 12, 1, 15)),
      ),
      findsOneWidget,
    );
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

  testWidgets('abre detalhes e permite cancelar ou excluir relato na fila', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final relato = relatoPendente([8], descricao: 'Fumaça na estrada');
    final fila = FilaEmMemoria([relato]);
    final envio = EnvioFake();
    await _abrir(tester, fila: fila, envio: envio);

    await tester.tap(find.textContaining('Fumaça na estrada'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes do relato'), findsOneWidget);
    expect(find.text(relato.id.protocolo(relato.criadoEm)), findsOneWidget);

    await tester.tap(find.text('Excluir relato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(fila.fila, hasLength(1));

    await tester.tap(find.text('Excluir relato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir deste dispositivo'));
    await tester.pumpAndSettle();
    expect(fila.fila, isEmpty);
    expect(envio.enviados, isEmpty);
    expect(find.text('Nenhum relato cadastrado'), findsOneWidget);
  });

  testWidgets('mostra os dados e o andamento do relato confirmado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final relato = relatoPendente([10], descricao: 'Fumaça perto da ponte');
    final enviadoEm = relato.criadoEm.add(const Duration(minutes: 5));
    final confirmadoEm = enviadoEm.add(const Duration(minutes: 10));
    final detalhes = DetalhesEmMemoria()
      ..detalhes = {
        relato.id.valor: DetalhesRelato(
          latitude: relato.latitude,
          longitude: relato.longitude,
          relatadoEm: relato.criadoEm,
          descricao: relato.descricao,
          confirmadoEm: confirmadoEm,
        ),
      };
    await _abrir(
      tester,
      envios: EnviosEmMemoria()..envios = {relato.id.valor: enviadoEm},
      detalhes: detalhes,
      agora: confirmadoEm,
    );

    await tester.tap(_registro(relato.id.valor));
    await tester.pumpAndSettle();
    expect(find.text('Detalhes do relato'), findsOneWidget);
    expect(find.text('Fumaça perto da ponte'), findsOneWidget);
    expect(find.textContaining('Latitude: -12.97111'), findsOneWidget);
    expect(find.text('Andamento do relato'), findsOneWidget);
    expect(find.text('Confirmado'), findsWidgets);
  });

  testWidgets('exclui enviado antigo localmente sem apagar o hash', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final relato = relatoPendente([9]);
    final envios = EnviosEmMemoria()
      ..envios = {relato.id.valor: relato.criadoEm};
    final detalhes = DetalhesEmMemoria();
    await _abrir(tester, envios: envios, detalhes: detalhes);

    await tester.tap(_registro(relato.id.valor));
    await tester.pumpAndSettle();
    expect(find.text('Localização não armazenada'), findsOneWidget);

    await tester.tap(find.text('Excluir relato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir deste dispositivo'));
    await tester.pumpAndSettle();
    expect(_registro(relato.id.valor), findsNothing);
    expect(envios.envios.containsKey(relato.id.valor), isTrue);
    expect(detalhes.excluidos, contains(relato.id.valor));
  });

  group('status e filtros (#82)', () {
    final agora = DateTime(2026, 12, 3, 15);
    final confirmado = relatoPendente([1], descricao: 'Fumaça perto da mata');
    final esperando = relatoPendente([2], descricao: 'Odor forte e névoa');
    final antigo = relatoPendente([3], descricao: 'Fumaça no terreno baldio');

    DetalhesRelato detalhe(DateTime relatadoEm, String descricao) =>
        DetalhesRelato(
          latitude: -12.97,
          longitude: -38.51,
          relatadoEm: relatadoEm,
          descricao: descricao,
        );

    Future<DetalhesEmMemoria> abrirComTres(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final umaHora = agora.subtract(const Duration(hours: 1));
      final doisDias = agora.subtract(const Duration(days: 2));
      final detalhes = DetalhesEmMemoria()
        ..detalhes = {
          confirmado.id.valor: detalhe(umaHora, 'Fumaça perto da mata'),
          esperando.id.valor: detalhe(umaHora, 'Odor forte e névoa'),
          antigo.id.valor: detalhe(doisDias, 'Fumaça no terreno baldio'),
        };
      await _abrir(
        tester,
        envios: EnviosEmMemoria()
          ..envios = {
            confirmado.id.valor: umaHora,
            esperando.id.valor: umaHora,
            antigo.id.valor: doisDias,
          },
        detalhes: detalhes,
        agora: agora,
        // O relato confirmado está num grupo com um foco do INPE.
        agrupados: RelatosAgrupados(
          grupos: [
            GrupoRelatos(
              latitude: -12.97,
              longitude: -38.51,
              focoId: 'foco-1',
              relatos: [
                RelatoFumaca(
                  id: confirmado.id.valor,
                  latitude: -12.97,
                  longitude: -38.51,
                  enviadoEm: umaHora,
                ),
              ],
            ),
          ],
        ),
      );
      return detalhes;
    }

    Finder selo(RelatoPendente relato, String status) => find.descendant(
      of: _registro(relato.id.valor),
      matching: find.text(status),
    );

    testWidgets('mostra a descrição, o protocolo e o status de cada um', (
      tester,
    ) async {
      await abrirComTres(tester);

      expect(find.text('Todos (3)'), findsOneWidget);
      expect(find.text('Fumaça perto da mata'), findsOneWidget);
      expect(selo(confirmado, 'Confirmado'), findsOneWidget);
      expect(selo(esperando, 'Enviado'), findsOneWidget);
      expect(selo(antigo, 'Não confirmado'), findsOneWidget);
    });

    testWidgets('os filtros mostram só os relatos daquele status', (
      tester,
    ) async {
      await abrirComTres(tester);

      await tester.ensureVisible(find.text('Confirmados'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmados'));
      await tester.pumpAndSettle();
      expect(_registro(confirmado.id.valor), findsOneWidget);
      expect(_registro(esperando.id.valor), findsNothing);
      expect(_registro(antigo.id.valor), findsNothing);

      await tester.ensureVisible(find.text('Não confirmados'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Não confirmados'));
      await tester.pumpAndSettle();
      expect(_registro(antigo.id.valor), findsOneWidget);
      expect(_registro(confirmado.id.valor), findsNothing);

      await tester.ensureVisible(find.text('Todos (3)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos (3)'));
      await tester.pumpAndSettle();
      expect(_registro(esperando.id.valor), findsOneWidget);
    });

    testWidgets('a confirmação fica guardada no celular', (tester) async {
      final detalhes = await abrirComTres(tester);
      await tester.pumpAndSettle();

      expect(detalhes.detalhes[confirmado.id.valor]!.confirmadoEm, agora);
      expect(detalhes.detalhes[esperando.id.valor]!.confirmadoEm, isNull);
    });
  });
}
