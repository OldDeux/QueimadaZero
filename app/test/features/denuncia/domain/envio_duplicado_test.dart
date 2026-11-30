import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/envios_local_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/envios_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/foto.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/evitar_envio_duplicado.dart';

/// Registro de envios guardado em memória.
class _EnviosEmMemoria implements EnviosLocalDataSource {
  Map<String, DateTime> envios = {};
  bool falhar = false;

  @override
  Future<Map<String, DateTime>> lerEnvios() async {
    if (falhar) throw const CacheException();
    return {...envios};
  }

  @override
  Future<void> gravarEnvios(Map<String, DateTime> envios) async {
    if (falhar) throw const CacheException();
    this.envios = {...envios};
  }
}

Foto _foto(List<int> bytes) =>
    Foto(bytes: Uint8List.fromList(bytes), largura: 1, altura: 1);

late _EnviosEmMemoria _local;
late DateTime _agora;

EnviosRepositoryImpl _repositorio() =>
    EnviosRepositoryImpl(_local, agora: () => _agora);

bool _valor(Result<bool> resultado) => (resultado as Success<bool>).value;

void main() {
  setUp(() {
    _local = _EnviosEmMemoria();
    _agora = DateTime(2026, 11, 30, 15);
  });

  group('IdentificadorRelato', () {
    test('a mesma foto gera sempre o mesmo identificador', () {
      final primeira = IdentificadorRelato.daFoto(_foto([1, 2, 3]));
      final reenvio = IdentificadorRelato.daFoto(_foto([1, 2, 3]));

      expect(reenvio, primeira);
      expect(primeira.valor, hasLength(64));
      // SHA-256 conhecido dos bytes 1, 2 e 3.
      expect(
        primeira.valor,
        '039058c6f2c0cb492c533b0a4d14ef77cc0f78abccced5287d84a1a2011cfb81',
      );
    });

    test('fotos diferentes geram identificadores diferentes', () {
      expect(
        IdentificadorRelato.daFoto(_foto([1, 2, 3])),
        isNot(IdentificadorRelato.daFoto(_foto([1, 2, 4]))),
      );
    });
  });

  group('envio sem duplicar', () {
    final id = IdentificadorRelato.daFoto(_foto([1, 2, 3]));

    test('um relato novo ainda não foi enviado', () async {
      final ja = await RelatoJaEnviado(_repositorio())(id);

      expect(_valor(ja), isFalse);
    });

    test('depois de registrado, o reenvio é reconhecido', () async {
      await RegistrarEnvio(_repositorio())(id);

      final ja = await RelatoJaEnviado(_repositorio())(id);

      expect(_valor(ja), isTrue);
      expect(_local.envios[id.valor], _agora);
    });

    test('outro relato continua liberado', () async {
      await RegistrarEnvio(_repositorio())(id);
      final outro = IdentificadorRelato.daFoto(_foto([9]));

      final ja = await RelatoJaEnviado(_repositorio())(outro);

      expect(_valor(ja), isFalse);
    });

    test('se não der para ler o registro, deixa enviar', () async {
      _local.falhar = true;

      final ja = await RelatoJaEnviado(_repositorio())(id);

      expect(_valor(ja), isFalse);
    });

    test('falha ao registrar vira CacheFailure', () async {
      _local.falhar = true;

      final resultado = await RegistrarEnvio(_repositorio())(id);

      expect((resultado as Failed).failure, isA<CacheFailure>());
    });

    test('guarda só os 200 envios mais recentes', () async {
      final registrar = RegistrarEnvio(_repositorio());
      for (var i = 0; i < EnviosRepositoryImpl.limite + 5; i++) {
        _agora = DateTime(2026, 11, 1).add(Duration(minutes: i));
        await registrar(IdentificadorRelato('relato-$i'));
      }

      expect(_local.envios, hasLength(EnviosRepositoryImpl.limite));
      expect(_local.envios.containsKey('relato-0'), isFalse);
      expect(_local.envios.containsKey('relato-204'), isTrue);
    });
  });
}
