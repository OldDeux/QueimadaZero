import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/core/usecase/usecase.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/envios_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/fila_relatos_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/historico_envios_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_enviado.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_fumaca.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/status_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/fila_relatos.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/status_relatos.dart';

import '../fakes.dart';

final _agora = DateTime(2026, 12, 3, 15);
final _relato = relatoPendente([1, 2, 3]);

RelatoEnviado _enviado({
  Duration ha = const Duration(hours: 1),
  bool confirmado = false,
}) {
  final em = _agora.subtract(ha);
  return RelatoEnviado(
    id: _relato.id,
    enviadoEm: em,
    detalhes: DetalhesRelato(
      latitude: -12.97,
      longitude: -38.51,
      relatadoEm: em,
      confirmadoEm: confirmado ? em : null,
    ),
  );
}

RelatoFumaca _fumaca(String id) => RelatoFumaca(
  id: id,
  latitude: -12.97,
  longitude: -38.51,
  enviadoEm: _agora,
);

RelatosAgrupados _grupo(List<String> ids, {String? focoId}) => RelatosAgrupados(
  grupos: [
    GrupoRelatos(
      latitude: -12.97,
      longitude: -38.51,
      focoId: focoId,
      relatos: [for (final id in ids) _fumaca(id)],
    ),
  ],
);

void main() {
  group('StatusRelatos', () {
    test('confirmado quando o grupo tem foco do INPE', () {
      expect(
        StatusRelatos.classificar(
          _enviado(),
          _grupo([_relato.id.valor], focoId: 'foco'),
          _agora,
        ),
        StatusRelato.confirmado,
      );
    });

    test('confirmado quando outras pessoas relataram perto', () {
      expect(
        StatusRelatos.classificar(
          _enviado(),
          _grupo([_relato.id.valor, 'outro']),
          _agora,
        ),
        StatusRelato.confirmado,
      );
    });

    test('sozinho e sem foco, continua enviado dentro de 24 horas', () {
      expect(
        StatusRelatos.classificar(
          _enviado(),
          _grupo([_relato.id.valor]),
          _agora,
        ),
        StatusRelato.enviado,
      );
      expect(
        StatusRelatos.classificar(_enviado(), null, _agora),
        StatusRelato.enviado,
      );
    });

    test('depois de 24 horas sem nada, não confirmado', () {
      expect(
        StatusRelatos.classificar(
          _enviado(ha: const Duration(hours: 25)),
          null,
          _agora,
        ),
        StatusRelato.naoConfirmado,
      );
    });

    test('o que já foi confirmado continua confirmado depois de 24 horas', () {
      expect(
        StatusRelatos.classificar(
          _enviado(ha: const Duration(days: 3), confirmado: true),
          null,
          _agora,
        ),
        StatusRelato.confirmado,
      );
    });
  });

  group('detalhes dos enviados', () {
    test('guarda posição, hora e descrição, e junta na lista', () async {
      final envios = EnviosEmMemoria()..envios = {_relato.id.valor: _agora};
      final detalhes = DetalhesEmMemoria();
      final historico = HistoricoEnviosRepositoryImpl(envios, detalhes);
      final relato = relatoPendente([1, 2, 3], descricao: 'Fumaça na encosta');

      await historico.guardarDetalhes(relato);
      final lista =
          (await historico.listar() as Success<List<RelatoEnviado>>).value;

      final guardado = lista.single.detalhes!;
      expect(guardado.latitude, relato.latitude);
      expect(guardado.descricao, 'Fumaça na encosta');
      expect(lista.single.relatadoEm, relato.criadoEm);
    });

    test('exclusão apaga detalhes, mas preserva a proteção contra reenvio', () async {
      final envios = EnviosEmMemoria()..envios = {_relato.id.valor: _agora};
      final detalhes = DetalhesEmMemoria();
      final historico = HistoricoEnviosRepositoryImpl(envios, detalhes);
      await historico.guardarDetalhes(_relato);

      expect(await historico.excluir(_relato.id), isA<Success<void>>());
      expect(detalhes.detalhes, isEmpty);
      expect(envios.envios.containsKey(_relato.id.valor), isTrue);

      // Nem uma atualização atrasada nem uma nova instância restaura o relato.
      await historico.guardarDetalhes(_relato);
      final reaberto = HistoricoEnviosRepositoryImpl(envios, detalhes);
      expect((await reaberto.listar()).getOrThrow(), isEmpty);
      expect(detalhes.detalhes, isEmpty);
      expect(
        (await EnviosRepositoryImpl(envios).jaEnviado(_relato.id)).getOrThrow(),
        isTrue,
      );
    });

    test('marca a confirmação uma vez só', () async {
      final detalhes = DetalhesEmMemoria();
      final historico = HistoricoEnviosRepositoryImpl(
        EnviosEmMemoria(),
        detalhes,
      );
      await historico.guardarDetalhes(_relato);

      await historico.marcarConfirmado(_relato.id, _agora);
      await historico.marcarConfirmado(
        _relato.id,
        _agora.add(const Duration(days: 1)),
      );

      expect(detalhes.detalhes[_relato.id.valor]!.confirmadoEm, _agora);
    });

    test(
      'sem conseguir ler os detalhes, a lista aparece do mesmo jeito',
      () async {
        final historico = HistoricoEnviosRepositoryImpl(
          EnviosEmMemoria()..envios = {_relato.id.valor: _agora},
          DetalhesEmMemoria()..falhar = true,
        );

        final lista =
            (await historico.listar() as Success<List<RelatoEnviado>>).value;

        expect(lista.single.detalhes, isNull);
        expect(lista.single.relatadoEm, _agora);
      },
    );

    test('a fila guarda os detalhes depois de enviar', () async {
      final relato = relatoPendente([7, 8], descricao: 'Fumaça escura');
      final envios = EnviosEmMemoria();
      final detalhes = DetalhesEmMemoria();

      await EnviarFila(
        FilaRelatosRepositoryImpl(FilaEmMemoria([relato])),
        EnvioFake(),
        EnviosRepositoryImpl(envios),
        historico: HistoricoEnviosRepositoryImpl(envios, detalhes),
      )(const NoParams());

      expect(detalhes.detalhes[relato.id.valor]!.descricao, 'Fumaça escura');
    });
  });
}
