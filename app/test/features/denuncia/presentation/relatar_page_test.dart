import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/router/rotas.dart';
import 'package:queimada_zero/core/theme/app_theme.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/camera_datasource.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/foto.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/origem_foto.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/foto_repository.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/relatar_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/pages/relato_enviado_page.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/denuncia_providers.dart';
import 'package:queimada_zero/features/denuncia/presentation/providers/fila_relatos_providers.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/main.dart';

import '../../localizacao/fakes.dart';
import '../fakes.dart';

class _FotoRepositoryFake implements FotoRepository {
  _FotoRepositoryFake(this.resultado);

  final Result<Foto> resultado;
  Uint8List? recebido;

  @override
  Future<Result<Foto>> preparar(Uint8List original) async {
    recebido = original;
    return resultado;
  }
}

/// Câmera de mentira: devolve o que [capturar] mandar.
class _CameraFake implements CameraDataSource {
  _CameraFake(this._capturar);

  final Future<Uint8List?> Function(OrigemFoto) _capturar;

  @override
  Future<Uint8List?> capturar(OrigemFoto origem) => _capturar(origem);
}

Future<void> _abrir(
  WidgetTester tester, {
  Future<Uint8List?> Function(OrigemFoto)? capturar,
  FotoRepository? repositorio,
  Posicao? posicao,
  Stream<Posicao?>? posicoes,
  PreferenciasFake? preferencias,
  FilaEmMemoria? fila,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const RelatarPage()),
      GoRoute(
        path: Rotas.relatos,
        builder: (_, _) => const Scaffold(body: Text('Tela de relatos')),
      ),
      GoRoute(
        path: Rotas.relatoEnviado,
        builder: (_, state) => RelatoEnviadoPage(
          id: IdentificadorRelato(state.uri.queryParameters['id']!),
          relatadoEm: DateTime.parse(state.uri.queryParameters['em']!),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        cameraDataSourceProvider.overrideWithValue(
          _CameraFake(capturar ?? (_) async => null),
        ),
        if (repositorio != null)
          fotoRepositoryProvider.overrideWithValue(repositorio),
        preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
          preferencias ??
              PreferenciasFake(ativado: posicao != null || posicoes != null),
        ),
        posicaoProvider.overrideWith(
          (ref) => posicoes ?? Stream.value(posicao),
        ),
        filaRelatosLocalDataSourceProvider.overrideWithValue(
          fila ?? FilaEmMemoria(),
        ),
        enviosLocalDataSourceProvider.overrideWithValue(EnviosEmMemoria()),
        conexaoProvider.overrideWith((ref) => Stream.value(false)),
      ],
      child: MaterialApp.router(theme: AppTheme.claro, routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  final botao = find.text(texto);
  await tester.ensureVisible(botao);
  await tester.tap(botao);
  await tester.pumpAndSettle();
}

Finder _botaoComTexto<T extends Widget>(String texto) => find.ancestor(
  of: find.text(texto),
  matching: find.byWidgetPredicate((widget) => widget is T),
);

void main() {
  testWidgets('mostra as etapas do relato de fumaça', (tester) async {
    await _abrir(tester);

    expect(find.text('1. Foto da ocorrência'), findsOneWidget);
    expect(find.text('2. Localização'), findsOneWidget);
    expect(find.text('3. Descrição (opcional)'), findsOneWidget);
  });

  testWidgets('sem foto, o envio fica desativado', (tester) async {
    await _abrir(tester, posicao: posicaoDeTeste);
    await _tocar(tester, 'Confirmar localização');

    final botaoFoto = tester.widget<OutlinedButton>(
      _botaoComTexto<OutlinedButton>('Tirar foto'),
    );
    final botaoGaleria = tester.widget<OutlinedButton>(
      _botaoComTexto<OutlinedButton>('Escolher da galeria'),
    );
    final botaoEnviar = tester.widget<FilledButton>(
      _botaoComTexto<FilledButton>('Enviar relato'),
    );
    expect(botaoFoto.onPressed, isNotNull);
    expect(botaoGaleria.onPressed, isNotNull);
    expect(botaoEnviar.onPressed, isNull);
  });

  testWidgets('mostra a foto tratada e permite removê-la', (tester) async {
    final original = Uint8List.fromList([1, 2, 3]);
    final tratada = img.encodeJpg(img.Image(width: 2, height: 2));
    final repositorio = _FotoRepositoryFake(
      Success(Foto(bytes: tratada, largura: 2, altura: 2)),
    );
    OrigemFoto? origemUsada;
    await _abrir(
      tester,
      repositorio: repositorio,
      capturar: (origem) async {
        origemUsada = origem;
        return original;
      },
    );

    await _tocar(tester, 'Tirar foto');
    expect(origemUsada, OrigemFoto.camera);
    expect(repositorio.recebido, same(original));
    final imagem = tester.widget<Image>(find.byType(Image));
    expect((imagem.image as MemoryImage).bytes, same(tratada));
    expect(find.text('Tirar outra foto'), findsOneWidget);

    await _tocar(tester, 'Remover foto');
    expect(find.byType(Image), findsNothing);
    expect(find.text('Nenhuma foto adicionada'), findsOneWidget);
  });

  testWidgets('cancelar a galeria não gera erro nem foto', (tester) async {
    OrigemFoto? origemUsada;
    await _abrir(
      tester,
      capturar: (origem) async {
        origemUsada = origem;
        return null;
      },
    );

    await _tocar(tester, 'Escolher da galeria');
    expect(origemUsada, OrigemFoto.galeria);
    expect(find.text('Nenhuma foto adicionada'), findsOneWidget);
    expect(find.text('Remover foto'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra a falha do tratamento da foto', (tester) async {
    await _abrir(
      tester,
      capturar: (_) async => Uint8List.fromList([1]),
      repositorio: _FotoRepositoryFake(const Failed(ImagemFailure())),
    );

    await _tocar(tester, 'Tirar foto');
    expect(find.text(const ImagemFailure().message), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('trata falha de acesso à câmera', (tester) async {
    await _abrir(tester, capturar: (_) async => throw Exception('câmera'));

    await _tocar(tester, 'Tirar foto');
    expect(
      find.text('Não foi possível adicionar a foto. Tente novamente.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('impede outra captura enquanto aguarda a foto', (tester) async {
    final captura = Completer<Uint8List?>();
    await _abrir(tester, capturar: (_) => captura.future);
    final botao = _botaoComTexto<OutlinedButton>('Tirar foto');
    await tester.ensureVisible(botao);
    await tester.tap(botao);
    await tester.pump();

    expect(tester.widget<OutlinedButton>(botao).onPressed, isNull);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    captura.complete(null);
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(botao).onPressed, isNotNull);
  });

  testWidgets('permite preencher a descrição opcional localmente', (
    tester,
  ) async {
    await _abrir(tester);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Fumaça perto de casa');

    expect(find.text('Fumaça perto de casa'), findsOneWidget);
  });

  testWidgets('tela funciona em um celular de 320px', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _abrir(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  group('envio pela fila (#29)', () {
    Future<void> abrirComFoto(
      WidgetTester tester, {
      Posicao? posicao,
      Stream<Posicao?>? posicoes,
      PreferenciasFake? preferencias,
      FilaEmMemoria? fila,
    }) async {
      final tratada = img.encodeJpg(img.Image(width: 2, height: 2));
      await _abrir(
        tester,
        capturar: (_) async => Uint8List.fromList([1]),
        repositorio: _FotoRepositoryFake(
          Success(Foto(bytes: tratada, largura: 2, altura: 2)),
        ),
        posicao: posicao,
        posicoes: posicoes,
        preferencias: preferencias,
        fila: fila,
      );
      await _tocar(tester, 'Tirar foto');
    }

    testWidgets('sem localização, pede para ativar e não envia', (
      tester,
    ) async {
      await abrirComFoto(tester);

      expect(find.text('Ativar localização'), findsOneWidget);
      final botao = tester.widget<FilledButton>(
        _botaoComTexto<FilledButton>('Enviar relato'),
      );
      expect(botao.onPressed, isNull);
    });

    testWidgets('com foto e localização confirmada, guarda o relato na fila', (
      tester,
    ) async {
      final fila = FilaEmMemoria();
      await abrirComFoto(tester, posicao: posicaoDeTeste, fila: fila);
      expect(find.text('Sua localização atual'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(_botaoComTexto<FilledButton>('Enviar relato'))
            .onPressed,
        isNull,
      );
      await _tocar(tester, 'Confirmar localização');
      expect(find.text('Localização confirmada'), findsOneWidget);

      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Fumaça na encosta');
      await _tocar(tester, 'Enviar relato');

      expect(fila.fila.single.descricao, 'Fumaça na encosta');
      expect(fila.fila.single.latitude, posicaoDeTeste.latitude);
      expect(fila.fila.single.longitude, posicaoDeTeste.longitude);
      // Abre a confirmação (#81). Sem conexão, o relato fica guardado.
      expect(find.text('Obrigado por avisar!'), findsOneWidget);
      expect(find.text('RELATO GUARDADO'), findsOneWidget);
      expect(
        find.text(fila.fila.single.id.protocolo(DateTime.now())),
        findsOneWidget,
      );
    });

    testWidgets('GPS atualiza sem trocar as coordenadas confirmadas', (
      tester,
    ) async {
      final fila = FilaEmMemoria();
      final posicoes = StreamController<Posicao?>.broadcast();
      addTearDown(posicoes.close);
      await abrirComFoto(tester, posicoes: posicoes.stream, fila: fila);
      expect(find.text('Buscando localização...'), findsOneWidget);
      expect(find.text('Ativar localização'), findsNothing);
      posicoes.add(posicaoDeTeste);
      await tester.pumpAndSettle();
      await _tocar(tester, 'Confirmar localização');
      final nova = Posicao(
        latitude: -12.950000,
        longitude: -38.490000,
        precisaoMetros: 5,
        horario: DateTime(2026, 12, 2),
      );
      posicoes.add(nova);
      await tester.pumpAndSettle();
      expect(find.text('Localização confirmada'), findsOneWidget);
      expect(
        find.text('Latitude: ${posicaoDeTeste.latitude.toStringAsFixed(6)}'),
        findsOneWidget,
      );
      await _tocar(tester, 'Enviar relato');
      expect(fila.fila.single.latitude, posicaoDeTeste.latitude);
      expect(fila.fila.single.longitude, posicaoDeTeste.longitude);
    });

    testWidgets('atualizar localização exige confirmar novamente', (
      tester,
    ) async {
      await abrirComFoto(tester, posicao: posicaoDeTeste);
      await _tocar(tester, 'Confirmar localização');
      await _tocar(tester, 'Atualizar localização');
      expect(find.text('Confirmar localização'), findsOneWidget);
      expect(find.text('Localização confirmada'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(_botaoComTexto<FilledButton>('Enviar relato'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('GPS com falha invalida a confirmação e bloqueia o envio', (
      tester,
    ) async {
      final posicoes = StreamController<Posicao?>.broadcast();
      addTearDown(posicoes.close);
      await abrirComFoto(tester, posicoes: posicoes.stream);
      posicoes.add(posicaoDeTeste);
      await tester.pumpAndSettle();
      await _tocar(tester, 'Confirmar localização');
      posicoes.addError(const LocalizacaoFailure('O GPS está desligado.'));
      await tester.pumpAndSettle();
      expect(find.text('O GPS está desligado.'), findsOneWidget);
      expect(find.text('Tentar novamente'), findsOneWidget);
      expect(find.text('Localização confirmada'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(_botaoComTexto<FilledButton>('Enviar relato'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('desativar a localização invalida a confirmação anterior', (
      tester,
    ) async {
      final preferencias = PreferenciasFake(ativado: true);
      await abrirComFoto(
        tester,
        posicao: posicaoDeTeste,
        preferencias: preferencias,
      );
      await _tocar(tester, 'Confirmar localização');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(RelatarPage)),
        listen: false,
      );
      await container.read(rastreamentoProvider.notifier).desativar();
      await tester.pumpAndSettle();
      expect(find.text('Localização desligada'), findsOneWidget);
      expect(find.text('Localização confirmada'), findsNothing);
      preferencias.ativado = true;
      container.invalidate(rastreamentoProvider);
      await tester.pumpAndSettle();
      expect(find.text('Confirmar localização'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(_botaoComTexto<FilledButton>('Enviar relato'))
            .onPressed,
        isNull,
      );
    });
  });
}
