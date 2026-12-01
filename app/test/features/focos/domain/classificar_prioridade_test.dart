import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/prioridade_foco.dart';
import 'package:queimada_zero/features/focos/domain/usecases/classificar_prioridade.dart';
import 'package:queimada_zero/features/focos/domain/usecases/listar_focos_ativos.dart';

import '../fakes.dart';

PrioridadeFoco _classificar(
  double distanciaKm, {
  NivelRisco risco = NivelRisco.desconhecido,
  OcupacaoSolo ocupacao = OcupacaoSolo.desconhecida,
  int? indiceQualidadeAr,
  int? denuncias,
}) => ClassificarPrioridade.classificar(
  focoDeTeste(risco: risco, ocupacao: ocupacao),
  ContextoPrioridade(
    distanciaKm: distanciaKm,
    indiceQualidadeAr: indiceQualidadeAr,
    denuncias: denuncias,
  ),
);

void main() {
  group('notas de cada fator', () {
    test('a distância vale 1 até 2 km e zera nos 30 km', () {
      expect(ClassificarPrioridade.notaDistancia(0.5), 1);
      expect(ClassificarPrioridade.notaDistancia(2), 1);
      expect(ClassificarPrioridade.notaDistancia(16), closeTo(0.5, 0.001));
      expect(ClassificarPrioridade.notaDistancia(30), 0);
      expect(ClassificarPrioridade.notaDistancia(45), 0);
    });

    test('a cidade pesa mais que o pasto, e o pasto mais que a mata', () {
      expect(ClassificarPrioridade.notaOcupacao(OcupacaoSolo.urbana), 1);
      expect(ClassificarPrioridade.notaOcupacao(OcupacaoSolo.rural), 0.5);
      expect(
        ClassificarPrioridade.notaOcupacao(OcupacaoSolo.vegetacaoNativa),
        0,
      );
      expect(
        ClassificarPrioridade.notaOcupacao(OcupacaoSolo.desconhecida),
        isNull,
      );
    });

    test('o AQI chega ao máximo na faixa "ruim"', () {
      expect(ClassificarPrioridade.notaQualidadeAr(0), 0);
      expect(ClassificarPrioridade.notaQualidadeAr(100), 0.5);
      expect(ClassificarPrioridade.notaQualidadeAr(200), 1);
      expect(ClassificarPrioridade.notaQualidadeAr(420), 1);
    });

    test('cada relato a mais conta metade do anterior', () {
      expect(ClassificarPrioridade.notaDenuncias(0), 0);
      expect(ClassificarPrioridade.notaDenuncias(1), 0.5);
      expect(ClassificarPrioridade.notaDenuncias(2), 0.75);
      expect(ClassificarPrioridade.notaDenuncias(3), 0.875);
    });
  });

  group('classificação', () {
    test('foco a 1 km é prioridade alta só pela distância', () {
      final prioridade = _classificar(1);

      expect(prioridade.nivel, NivelPrioridade.alta);
      expect(prioridade.pontuacao, 1);
    });

    test('foco em área urbana a 5 km é alta, na mata é média', () {
      final cidade = _classificar(
        5,
        risco: NivelRisco.moderado,
        ocupacao: OcupacaoSolo.urbana,
      );
      final mata = _classificar(
        10,
        risco: NivelRisco.moderado,
        ocupacao: OcupacaoSolo.vegetacaoNativa,
      );

      expect(cidade.nivel, NivelPrioridade.alta);
      expect(mata.nivel, NivelPrioridade.media);
    });

    test('foco longe, na mata e com risco baixo é prioridade baixa', () {
      final prioridade = _classificar(
        25,
        risco: NivelRisco.baixo,
        ocupacao: OcupacaoSolo.vegetacaoNativa,
      );

      expect(prioridade.nivel, NivelPrioridade.baixa);
    });

    test('ar ruim e relatos de fumaça sobem a prioridade', () {
      final semDados = _classificar(
        15,
        risco: NivelRisco.moderado,
        ocupacao: OcupacaoSolo.rural,
      );
      final comDados = _classificar(
        15,
        risco: NivelRisco.moderado,
        ocupacao: OcupacaoSolo.rural,
        indiceQualidadeAr: 250,
        denuncias: 3,
      );

      expect(semDados.nivel, NivelPrioridade.media);
      expect(comDados.nivel, NivelPrioridade.alta);
      expect(comDados.pontuacao, greaterThan(semDados.pontuacao));
    });

    test('fator sem fonte sai da conta em vez de contar como zero', () {
      // Sem AQI e sem relatos, a nota da distância (0,5) é a pontuação.
      expect(_classificar(16).pontuacao, closeTo(0.5, 0.001));
      // Com AQI e relatos zerados, a mesma distância pesa menos.
      expect(
        _classificar(16, indiceQualidadeAr: 0, denuncias: 0).pontuacao,
        closeTo(0.2 / 0.7, 0.001),
      );
    });
  });

  test('o foco agrupado fica com a ocupação mais habitada', () {
    final grupo = ListarFocosAtivos.agrupar([
      focoDeTeste(id: 'a', ocupacao: OcupacaoSolo.vegetacaoNativa),
      focoDeTeste(
        id: 'b',
        idade: const Duration(minutes: 10),
        ocupacao: OcupacaoSolo.urbana,
      ),
    ]);

    expect(grupo.single.ocupacao, OcupacaoSolo.urbana);
  });
}
