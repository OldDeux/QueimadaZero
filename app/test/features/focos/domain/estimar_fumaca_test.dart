import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/geo/distancia.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/entities/vento.dart';
import 'package:queimada_zero/features/focos/domain/usecases/estimar_fumaca.dart';

import '../fakes.dart';

/// Vento vindo do norte: leva a fumaça para o sul.
const _ventoNorte = Vento(velocidadeKmh: 10, direcaoGraus: 0);

final _foco = focoDeTeste();

FocosAtivos _salvos({Vento? vento = _ventoNorte, bool doCache = true}) =>
    FocosAtivos(
      focos: [_foco],
      atualizadoEm: agoraDeTeste,
      doCache: doCache,
      vento: vento,
    );

FumacaEstimada _depoisDe(Duration tempo, {Vento vento = _ventoNorte}) =>
    EstimarFumaca.estimar(
      _salvos(vento: vento),
      agoraDeTeste.add(tempo),
    )[_foco.id]!;

void main() {
  group('quando estimar', () {
    test('com dados atuais do INPE, não estima', () {
      expect(
        EstimarFumaca.estimar(
          _salvos(doCache: false),
          agoraDeTeste.add(const Duration(hours: 2)),
        ),
        isEmpty,
      );
    });

    test('sem vento salvo, não estima', () {
      expect(
        EstimarFumaca.estimar(
          _salvos(vento: null),
          agoraDeTeste.add(const Duration(hours: 2)),
        ),
        isEmpty,
      );
    });

    test('sem vento nenhum, a fumaça fica no foco', () {
      expect(
        EstimarFumaca.estimar(
          _salvos(vento: const Vento(velocidadeKmh: 0, direcaoGraus: 0)),
          agoraDeTeste.add(const Duration(hours: 2)),
        ),
        isEmpty,
      );
    });
  });

  group('deslocamento', () {
    test('anda a velocidade do vento vezes o tempo, para onde ele sopra', () {
      final fumaca = _depoisDe(const Duration(hours: 2));

      expect(fumaca.deslocamentoKm, 20);
      // Vento do norte: a ponta fica 20 km ao sul do foco.
      expect(fumaca.latitude, lessThan(_foco.latitude));
      expect(fumaca.longitude, closeTo(_foco.longitude, 0.0001));
      expect(
        distanciaEmKm(
          _foco.latitude,
          _foco.longitude,
          fumaca.latitude,
          fumaca.longitude,
        ),
        closeTo(20, 0.01),
      );
    });

    test('depois de 6 horas, a área para de crescer', () {
      final fumaca = _depoisDe(
        const Duration(hours: 10),
        vento: const Vento(velocidadeKmh: 4, direcaoGraus: 0),
      );

      expect(fumaca.deslocamentoKm, 24);
    });

    test('não passa de 30 km, porque a fumaça se espalha', () {
      final fumaca = _depoisDe(
        const Duration(hours: 5),
        vento: const Vento(velocidadeKmh: 20, direcaoGraus: 0),
      );

      expect(fumaca.deslocamentoKm, EstimarFumaca.alcanceMaximoKm);
    });
  });

  group('distância até a fumaça', () {
    test('quem está no caminho da fumaça fica a quase zero', () {
      final fumaca = _depoisDe(const Duration(hours: 2));
      final noCaminho = pontoADistancia(
        _foco.latitude,
        _foco.longitude,
        180,
        10,
      );

      expect(
        fumaca.distanciaAte(noCaminho.latitude, noCaminho.longitude),
        lessThan(0.1),
      );
    });

    test('quem está ao lado mede até o ponto mais perto da faixa', () {
      final fumaca = _depoisDe(const Duration(hours: 2));
      final meio = pontoADistancia(_foco.latitude, _foco.longitude, 180, 10);
      final aoLado = pontoADistancia(meio.latitude, meio.longitude, 90, 5);

      expect(
        fumaca.distanciaAte(aoLado.latitude, aoLado.longitude),
        closeTo(5, 0.1),
      );
    });
  });

  group('Vento', () {
    test('a fumaça vai para o lado oposto de onde o vento vem', () {
      expect(_ventoNorte.rumoDaFumaca, 180);
      expect(const Vento(velocidadeKmh: 5, direcaoGraus: 270).rumoDaFumaca, 90);
    });

    test('diz de onde o vento vem', () {
      expect(
        const Vento(velocidadeKmh: 5, direcaoGraus: 45).origem,
        'nordeste',
      );
      expect(const Vento(velocidadeKmh: 5, direcaoGraus: 350).origem, 'norte');
      expect(const Vento(velocidadeKmh: 5, direcaoGraus: 200).origem, 'sul');
    });
  });
}
