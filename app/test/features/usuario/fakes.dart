import 'package:flutter_riverpod/misc.dart';
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/features/usuario/data/datasources/usuario_local_datasource.dart';
import 'package:queimada_zero/features/usuario/presentation/providers/usuario_providers.dart';

/// Nome guardado em memória. Com [falhar], toda leitura e gravação dá erro.
class UsuarioEmMemoria implements UsuarioLocalDataSource {
  UsuarioEmMemoria({this.nome, this.falhar = false});

  String? nome;
  bool falhar;

  void _conferir() {
    if (falhar) throw const CacheException('Não foi possível salvar seu nome.');
  }

  @override
  Future<String?> lerNome() async {
    _conferir();
    return nome;
  }

  @override
  Future<void> salvarNome(String nome) async {
    _conferir();
    this.nome = nome;
  }

  @override
  Future<void> apagarNome() async {
    _conferir();
    nome = null;
  }
}

/// Para os testes que abrem o app inteiro já com alguém que entrou (#9).
Override usuarioQueEntrou([String nome = 'Maíra']) =>
    usuarioLocalDataSourceProvider.overrideWithValue(
      UsuarioEmMemoria(nome: nome),
    );
