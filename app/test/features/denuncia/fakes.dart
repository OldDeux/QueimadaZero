import 'dart:typed_data';

import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/detalhes_envios_local_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/envios_local_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/fila_relatos_local_datasource.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/foto.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_enviado.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/relato_pendente.dart';
import 'package:queimada_zero/features/denuncia/domain/repositories/fila_relatos_repository.dart';

/// Foto de teste com os [bytes] dados.
Foto fotoDeTeste([List<int> bytes = const [1, 2, 3]]) =>
    Foto(bytes: Uint8List.fromList(bytes), largura: 1, altura: 1);

RelatoPendente relatoPendente(
  List<int> bytes, {
  DateTime? criadoEm,
  String? descricao,
}) {
  final foto = fotoDeTeste(bytes);
  return RelatoPendente(
    id: IdentificadorRelato.daFoto(foto),
    foto: foto,
    latitude: -12.97111,
    longitude: -38.51083,
    criadoEm: criadoEm ?? DateTime(2026, 12, 1, 14),
    descricao: descricao,
  );
}

/// Fila guardada em memória.
class FilaEmMemoria implements FilaRelatosLocalDataSource {
  FilaEmMemoria([List<RelatoPendente>? fila]) : fila = [...?fila];

  List<RelatoPendente> fila;
  bool falhar = false;

  @override
  Future<List<RelatoPendente>> ler() async {
    if (falhar) throw const CacheException();
    return [...fila];
  }

  @override
  Future<void> gravar(List<RelatoPendente> fila) async {
    if (falhar) throw const CacheException();
    this.fila = [...fila];
  }
}

/// Registro de envios (#28) guardado em memória.
class EnviosEmMemoria implements EnviosLocalDataSource {
  Map<String, DateTime> envios = {};

  @override
  Future<Map<String, DateTime>> lerEnvios() async => {...envios};

  @override
  Future<void> gravarEnvios(Map<String, DateTime> envios) async =>
      this.envios = {...envios};
}

/// Servidor de mentira: devolve [falha] para os ids em [falhar] e anota os
/// enviados.
class EnvioFake implements EnvioRelatosRepository {
  final enviados = <String>[];
  final falhar = <String, Failure>{};

  @override
  Future<Result<void>> enviar(RelatoPendente relato) async {
    if (falhar[relato.id.valor] case final falha?) return Failed(falha);
    enviados.add(relato.id.valor);
    return const Success(null);
  }
}

/// Detalhes dos enviados (#82) guardados em memória.
class DetalhesEmMemoria implements DetalhesEnviosLocalDataSource {
  Map<String, DetalhesRelato> detalhes = {};
  Set<String> excluidos = {};
  bool falhar = false;

  @override
  Future<Set<String>> lerExcluidos() async => {...excluidos};

  @override
  Future<void> gravarExcluidos(Set<String> ids) async {
    excluidos = {...ids};
  }

  @override
  Future<Map<String, DetalhesRelato>> ler() async {
    if (falhar) throw const CacheException();
    return {...detalhes};
  }

  @override
  Future<void> gravar(Map<String, DetalhesRelato> detalhes) async {
    if (falhar) throw const CacheException();
    this.detalhes = {...detalhes};
  }
}
