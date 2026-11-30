import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/alertas/data/repositories/alertas_repository_impl.dart';
import 'package:queimada_zero/features/alertas/domain/distancia.dart';
import 'package:queimada_zero/features/alertas/domain/entities/alerta_proximidade.dart';
import 'package:queimada_zero/features/alertas/domain/usecases/verificar_proximidade.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';

import '../fakes.dart';

Posicao _posicao({double latitude = latitudeBase}) => Posicao(
  latitude: latitude,
  longitude: longitudeBase,
  precisaoMetros: 10,
  horario: DateTime(2026, 11, 30, 14, 20),
);

List<AlertaProximidade> _valor(Result<List<AlertaProximidade>> resultado) =>
    (resultado as Success<List<AlertaProximidade>>).value;

void main() {
  group('distanciaEmKm', () {
    test('é zero no mesmo ponto', () {
      expect(
        distanciaEmKm(latitudeBase, longitudeBase, latitudeBase, longitudeBase),
        0,
      );
    });

    test('1 grau de latitude vale cerca de 111 km', () {
      expect(distanciaEmKm(0, 0, 1, 0), closeTo(111.19, 0.01));
    });

    test('calcula a distância até os focos de teste', () {
      double ate(foco) => distanciaEmKm(
        latitudeBase,
        longitudeBase,
        foco.latitude,
        foco.longitude,
      );
      expect(ate(focoPerto), closeTo(3.2, 0.05));
      expect(ate(focoMedio), closeTo(7.5, 0.05));
      expect(ate(focoLonge), closeTo(25, 0.05));
    });
  });

  group('VerificarProximidade', () {
    late AlertasEmMemoria historico;
    late VerificarProximidade verificar;

    setUp(() {
      historico = AlertasEmMemoria();
      verificar = VerificarProximidade(
        AlertasRepositoryImpl(historico),
        agora: () => DateTime(2026, 11, 30, 14, 26),
      );
    });

    test(
      'alerta os focos dentro do raio, do mais perto ao mais longe',
      () async {
        final novos = _valor(
          await verificar(
            VerificarProximidadeParams(
              posicao: _posicao(),
              focos: [focoLonge, focoMedio, focoPerto],
            ),
          ),
        );

        expect(novos.map((a) => a.focoId), ['perto', 'medio']);
        expect(novos.first.distanciaKm, closeTo(3.2, 0.05));
        expect(historico.alertas, hasLength(2));
      },
    );

    test('não alerta de novo o mesmo foco', () async {
      final params = VerificarProximidadeParams(
        posicao: _posicao(),
        focos: [focoPerto],
      );

      expect(_valor(await verificar(params)), hasLength(1));
      expect(_valor(await verificar(params)), isEmpty);
      expect(historico.alertas, hasLength(1));
    });

    test('ao chegar perto de um foco, gera o alerta dele', () async {
      // A 20 km do foco "perto": fora do raio.
      final longe = VerificarProximidadeParams(
        posicao: _posicao(latitude: -13.12),
        focos: [focoPerto],
      );
      expect(_valor(await verificar(longe)), isEmpty);

      final perto = VerificarProximidadeParams(
        posicao: _posicao(),
        focos: [focoPerto],
      );
      expect(_valor(await verificar(perto)).single.focoId, 'perto');
    });
  });
}
