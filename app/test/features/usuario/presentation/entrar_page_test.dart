import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/app.dart';
import 'package:queimada_zero/features/usuario/presentation/providers/usuario_providers.dart';
import 'package:queimada_zero/main.dart';

import '../fakes.dart';

late UsuarioEmMemoria _local;

Future<void> _abrirApp(WidgetTester tester) async {
  // Tela de celular.
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [usuarioLocalDataSourceProvider.overrideWithValue(_local)],
      child: const QueimadaZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _campoNome => find.widgetWithText(TextField, 'Seu nome');

Future<void> _tocarEmEntrar(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Entrar'));
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _local = UsuarioEmMemoria());

  testWidgets('na primeira vez, abre a tela de entrada e não a Home', (
    tester,
  ) async {
    await _abrirApp(tester);

    expect(find.text('Como podemos te chamar?'), findsOneWidget);
    expect(find.text('Os relatos de fumaça continuam anônimos'), findsOne);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('sem nome não entra e mostra o erro no campo', (tester) async {
    await _abrirApp(tester);

    await _tocarEmEntrar(tester);

    expect(find.text('Digite seu nome para entrar.'), findsOneWidget);
    expect(find.text('Como podemos te chamar?'), findsOneWidget);
    expect(_local.nome, isNull);

    // O erro some quando a pessoa volta a digitar.
    await tester.enterText(_campoNome, 'M');
    await tester.pump();
    expect(find.text('Digite seu nome para entrar.'), findsNothing);
  });

  testWidgets('com nome, salva e vai para a Home', (tester) async {
    await _abrirApp(tester);

    await tester.enterText(_campoNome, ' Maíra ');
    await _tocarEmEntrar(tester);

    expect(_local.nome, 'Maíra');
    expect(find.text('Estou vendo fumaça'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('o teclado também entra, pelo botão de concluir', (tester) async {
    await _abrirApp(tester);

    await tester.enterText(_campoNome, 'Maíra');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Estou vendo fumaça'), findsOneWidget);
  });

  testWidgets('quem já entrou abre direto na Home', (tester) async {
    _local.nome = 'Maíra';
    await _abrirApp(tester);

    expect(find.text('Como podemos te chamar?'), findsNothing);
    expect(find.text('Estou vendo fumaça'), findsOneWidget);
  });

  testWidgets('se não der para salvar, avisa e continua na entrada', (
    tester,
  ) async {
    await _abrirApp(tester);
    _local.falhar = true;

    await tester.enterText(_campoNome, 'Maíra');
    await _tocarEmEntrar(tester);

    expect(find.text('Não foi possível salvar seu nome.'), findsOneWidget);
    expect(find.text('Como podemos te chamar?'), findsOneWidget);
  });

  testWidgets('as configurações mostram o nome, e sair volta para a entrada', (
    tester,
  ) async {
    _local.nome = 'Maíra';
    await _abrirApp(tester);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    expect(find.text('Maíra'), findsOneWidget);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(_local.nome, isNull);
    expect(find.text('Como podemos te chamar?'), findsOneWidget);
  });
}
