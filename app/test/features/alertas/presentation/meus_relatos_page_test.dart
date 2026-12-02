import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/meus_relatos_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/fila_relatos_providers.dart';

import '../../denuncia/fakes.dart';

Future<void> _abrir(WidgetTester tester, {FilaEmMemoria? fila}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        filaRelatosLocalDataSourceProvider.overrideWithValue(
          fila ?? FilaEmMemoria(),
        ),
        conexaoProvider.overrideWith((ref) => Stream.value(false)),
      ],
      child: const MaterialApp(home: MeusRelatosPage()),
    ),
  );
  await tester.pumpAndSettle();
}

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
}
