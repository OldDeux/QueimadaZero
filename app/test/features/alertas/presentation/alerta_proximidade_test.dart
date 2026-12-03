import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/app.dart';
import 'package:queimada_zero/features/alertas/domain/entities/preferencias_alerta.dart';
import 'package:queimada_zero/core/presentation/formatacao.dart';
import 'package:queimada_zero/features/alertas/presentation/providers/alertas_providers.dart';
import 'package:queimada_zero/features/focos/presentation/providers/focos_providers.dart';
import 'package:queimada_zero/features/focos/presentation/widgets/focos_mapa.dart';
import 'package:queimada_zero/features/localizacao/presentation/providers/localizacao_providers.dart';
import 'package:queimada_zero/main.dart';

import '../../focos/mapa_falso.dart';
import '../../localizacao/fakes.dart';
import '../../usuario/fakes.dart';
import '../fakes.dart';

late GpsFake _gps;
late PreferenciasFake _localizacao;
late AlertasEmMemoria _alertas;
late List<String> _chamadas;

Future<void> _abrirApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375 * 3, 812 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: semNovaTentativa,
      overrides: [
        usuarioQueEntrou(),
        gpsDataSourceProvider.overrideWithValue(_gps),
        preferenciasLocalizacaoDataSourceProvider.overrideWithValue(
          _localizacao,
        ),
        alertasLocalDataSourceProvider.overrideWithValue(_alertas),
        focosRepositoryProvider.overrideWithValue(
          FocosFake([focoPerto, focoLonge]),
        ),
        tileProviderProvider.overrideWithValue(TileProviderFalso()),
      ],
      child: const QueimadaZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _andarAte(WidgetTester tester) async {
  _gps.controlador.add(posicaoDeTeste);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    _gps = GpsFake();
    _localizacao = PreferenciasFake(ativado: true);
    _alertas = AlertasEmMemoria();
    _chamadas = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (chamada) async {
          if (chamada.method == 'HapticFeedback.vibrate') {
            _chamadas.add('vibração');
          } else if (chamada.method == 'SystemSound.play') {
            _chamadas.add('som');
          }
          return null;
        });
  });

  testWidgets('abre o alerta com a distância, som e vibração', (tester) async {
    await _abrirApp(tester);
    await _andarAte(tester);

    expect(find.text('Alerta de proximidade'), findsOne);
    expect(find.text('Você está a 3,2 km de uma queimada.'), findsOne);
    expect(find.text('Crítico'), findsOne);
    expect(_chamadas, ['vibração', 'som']);
  });

  testWidgets('não repete o alerta do mesmo foco ao mudar de posição', (
    tester,
  ) async {
    await _abrirApp(tester);
    await _andarAte(tester);
    await tester.ensureVisible(find.text('Marcar como visto'));
    await tester.tap(find.text('Marcar como visto'));
    await tester.pumpAndSettle();
    expect(find.text('Alerta de proximidade'), findsNothing);

    await _andarAte(tester);

    expect(find.text('Alerta de proximidade'), findsNothing);
    expect(_alertas.alertas.single.visto, isTrue);
  });

  testWidgets('respeita o som e a vibração desligados', (tester) async {
    _alertas.preferencias = const PreferenciasAlerta(
      som: false,
      vibracao: false,
    );
    await _abrirApp(tester);
    await _andarAte(tester);

    expect(find.text('Alerta de proximidade'), findsOne);
    expect(_chamadas, isEmpty);
  });

  testWidgets('com a localização desligada, não alerta', (tester) async {
    _localizacao.ativado = false;
    await _abrirApp(tester);

    expect(_gps.ligado, isFalse);
    expect(find.text('Alerta de proximidade'), findsNothing);
    expect(_alertas.alertas, isEmpty);
  });

  test('formata a distância e o dia no padrão brasileiro', () {
    expect(Formatacao.distancia(0.8), '800 m');
    expect(Formatacao.distancia(3.24), '3,2 km');
    final agora = DateTime(2026, 11, 30, 15);
    expect(
      Formatacao.dia(DateTime(2026, 11, 30, 14, 26), agora: agora),
      'Hoje, 14:26',
    );
    expect(
      Formatacao.dia(DateTime(2026, 11, 29, 18, 10), agora: agora),
      'Ontem, 18:10',
    );
    expect(
      Formatacao.dia(DateTime(2026, 9, 2, 17, 40), agora: agora),
      '02/09, 17:40',
    );
  });
}
