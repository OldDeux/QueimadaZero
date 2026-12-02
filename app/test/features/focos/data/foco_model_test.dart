import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/features/focos/data/models/foco_model.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';

import '../fakes.dart';

void main() {
  test('lê um foco do GeoJSON do INPE', () {
    final foco = FocoModel.fromInpe(featureInpe());

    expect(foco.id, '31311616-9cb9-358e-aacc-aa0fbcfa4e49');
    expect(foco.latitude, -12.88946);
    expect(foco.longitude, -38.33707);
    expect(foco.detectadoEm, DateTime.utc(2026, 11, 30, 15, 32));
    expect(foco.risco, NivelRisco.alto);
    expect(foco.local, 'Lauro de Freitas, BA');
    expect(foco.ocupacao, OcupacaoSolo.rural);
  });

  test('converte a vegetação do INPE na ocupação do solo', () {
    expect(
      FocoModel.ocupacaoDoInpe(
        'Corpos agua/Solos expostos/Mineracao/Areas urbanas e construidas/'
        'neve e gelo',
      ),
      OcupacaoSolo.urbana,
    );
    expect(
      FocoModel.ocupacaoDoInpe('Pastagens e gramíneas'),
      OcupacaoSolo.rural,
    );
    expect(
      FocoModel.ocupacaoDoInpe('Agricultura e diversos'),
      OcupacaoSolo.rural,
    );
    expect(
      FocoModel.ocupacaoDoInpe('Floresta Ombrófila densa'),
      OcupacaoSolo.vegetacaoNativa,
    );
    expect(
      FocoModel.ocupacaoDoInpe('Savana; Caatinga aberta'),
      OcupacaoSolo.vegetacaoNativa,
    );
    expect(FocoModel.ocupacaoDoInpe(null), OcupacaoSolo.desconhecida);
    expect(FocoModel.ocupacaoDoInpe(' '), OcupacaoSolo.desconhecida);
  });

  test('converte o risco de fogo nas faixas do INPE', () {
    expect(FocoModel.riscoDoInpe(0.1), NivelRisco.baixo);
    expect(FocoModel.riscoDoInpe(0.4), NivelRisco.baixo);
    expect(FocoModel.riscoDoInpe(0.58), NivelRisco.moderado);
    expect(FocoModel.riscoDoInpe(0.91), NivelRisco.alto);
    expect(FocoModel.riscoDoInpe(1), NivelRisco.critico);
    expect(FocoModel.riscoDoInpe(-999), NivelRisco.desconhecido);
    expect(FocoModel.riscoDoInpe(null), NivelRisco.desconhecido);
  });

  test('escreve o município com as preposições em minúscula', () {
    expect(
      FocoModel.localDoInpe('SÃO GONÇALO DOS CAMPOS', 'BAHIA'),
      'São Gonçalo dos Campos, BA',
    );
    expect(FocoModel.localDoInpe('BREJÕES', 'Estado novo'), 'Brejões');
    expect(FocoModel.localDoInpe('', 'BAHIA'), isNull);
  });

  test('recusa um foco sem coordenadas', () {
    final feature = featureInpe();
    (feature['properties'] as Map).remove('latitude');

    expect(() => FocoModel.fromInpe(feature), throwsFormatException);
  });

  test('o formato do cache volta igual', () {
    final foco = focoDeTeste(
      risco: NivelRisco.desconhecido,
      local: null,
      ocupacao: OcupacaoSolo.urbana,
    );
    final copia = FocoModel.fromJson(FocoModel.toJson(foco));

    expect(copia.id, foco.id);
    expect(copia.latitude, foco.latitude);
    expect(copia.longitude, foco.longitude);
    expect(copia.risco, foco.risco);
    expect(copia.detectadoEm, foco.detectadoEm);
    expect(copia.local, isNull);
    expect(copia.ocupacao, OcupacaoSolo.urbana);
  });

  test('o cache de antes da ocupação continua legível', () {
    final json = FocoModel.toJson(focoDeTeste())..remove('ocupacao');

    expect(FocoModel.fromJson(json).ocupacao, OcupacaoSolo.desconhecida);
  });
}
