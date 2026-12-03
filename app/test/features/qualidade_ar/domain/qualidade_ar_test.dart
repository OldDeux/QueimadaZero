import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/localizacao/domain/entities/posicao.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/entities/qualidade_ar.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/repositories/qualidade_ar_repository.dart';
import 'package:queimada_zero/features/qualidade_ar/domain/usecases/buscar_qualidade_ar.dart';

final _aracaju = Posicao(
  latitude: -10.9,
  longitude: -37,
  precisaoMetros: 10,
  horario: DateTime.utc(2026, 11, 24),
);

class _RepositorioFalso implements QualidadeArRepository {
  _RepositorioFalso(this.resposta);

  final Result<QualidadeAr> resposta;
  Posicao? consultada;

  @override
  Future<Result<QualidadeAr>> buscarAtual(Posicao posicao) async {
    consultada = posicao;
    return resposta;
  }
}

void main() {
  test('o índice vira um dos 5 níveis do protótipo', () {
    expect(NivelQualidadeAr.doIndice(0), NivelQualidadeAr.boa);
    expect(NivelQualidadeAr.doIndice(50), NivelQualidadeAr.boa);
    expect(NivelQualidadeAr.doIndice(51), NivelQualidadeAr.moderada);
    expect(NivelQualidadeAr.doIndice(100), NivelQualidadeAr.moderada);
    expect(NivelQualidadeAr.doIndice(101), NivelQualidadeAr.ruim);
    expect(NivelQualidadeAr.doIndice(150), NivelQualidadeAr.ruim);
    expect(NivelQualidadeAr.doIndice(200), NivelQualidadeAr.muitoRuim);
    expect(NivelQualidadeAr.doIndice(201), NivelQualidadeAr.pessima);
    expect(NivelQualidadeAr.doIndice(500), NivelQualidadeAr.pessima);
  });

  test('cada nível tem 3 cuidados para "O que fazer agora"', () {
    for (final nivel in NivelQualidadeAr.values) {
      expect(nivel.cuidados, hasLength(3), reason: nivel.rotulo);
    }
  });

  test('os nomes são os mesmos da escala do protótipo', () {
    expect(NivelQualidadeAr.values.map((n) => n.rotulo), [
      'Boa',
      'Moderada',
      'Ruim',
      'Muito ruim',
      'Péssima',
    ]);
  });

  test('busca a qualidade do ar da localização informada', () async {
    final qualidade = QualidadeAr(
      indice: 78,
      pm25: 24.5,
      atualizadoEm: DateTime.utc(2026, 11, 24, 17),
    );
    final repositorio = _RepositorioFalso(Success(qualidade));

    final resultado = await BuscarQualidadeAr(repositorio)(_aracaju);

    expect((resultado as Success<QualidadeAr>).value, qualidade);
    expect(repositorio.consultada, _aracaju);
  });

  test('repassa a falha do repositório', () async {
    final buscar = BuscarQualidadeAr(
      _RepositorioFalso(const Failed(NetworkFailure())),
    );

    final resultado = await buscar(_aracaju);

    expect((resultado as Failed<QualidadeAr>).failure, isA<NetworkFailure>());
  });
}
