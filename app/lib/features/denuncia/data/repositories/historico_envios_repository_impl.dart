import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_enviado.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/repositories/historico_envios_repository.dart';
import '../datasources/detalhes_envios_local_datasource.dart';
import '../datasources/envios_local_datasource.dart';
import 'envios_repository_impl.dart';

/// Lê o registro de envios da issue #28, sem alterá-lo, e junta os detalhes
/// guardados no envio (#82).
class HistoricoEnviosRepositoryImpl implements HistoricoEnviosRepository {
  HistoricoEnviosRepositoryImpl(this._local, this._detalhes);

  final EnviosLocalDataSource _local;
  final DetalhesEnviosLocalDataSource _detalhes;
  Future<void> _operacoes = Future.value();

  @override
  Future<Result<List<RelatoEnviado>>> listar() async {
    try {
      final registros = await _local.lerEnvios();
      final excluidos = await _detalhes.lerExcluidos();
      final detalhes = await _lerDetalhes();
      final relatos = [
        for (final registro in registros.entries)
          if (!excluidos.contains(registro.key))
            RelatoEnviado(
              id: IdentificadorRelato(registro.key),
              enviadoEm: registro.value,
              detalhes: detalhes[registro.key],
            ),
      ]..sort((a, b) => b.enviadoEm.compareTo(a.enviadoEm));
      return Success(relatos);
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }

  @override
  Future<Result<void>> guardarDetalhes(RelatoPendente relato) =>
      _alterar((detalhes) {
        detalhes[relato.id.valor] = DetalhesRelato(
          latitude: relato.latitude,
          longitude: relato.longitude,
          relatadoEm: relato.criadoEm,
          descricao: relato.descricao,
          confirmadoEm: detalhes[relato.id.valor]?.confirmadoEm,
        );
      });

  @override
  Future<Result<void>> marcarConfirmado(IdentificadorRelato id, DateTime em) =>
      _alterar((detalhes) {
        if (detalhes[id.valor] case final atual?) {
          detalhes[id.valor] = atual.confirmado(em);
        }
      });

  /// Remove os detalhes e oculta o registro, preservando o hash antirreenvio.
  @override
  Future<Result<void>> excluir(IdentificadorRelato id) => _serializar(() async {
    try {
      final registros = await _local.lerEnvios();
      final excluidos = await _detalhes.lerExcluidos();
      final detalhes = await _detalhes.ler();
      detalhes.remove(id.valor);
      await _detalhes.gravar(detalhes);
      excluidos.retainAll(registros.keys.toSet());
      if (registros.containsKey(id.valor)) excluidos.add(id.valor);
      await _detalhes.gravarExcluidos(excluidos);
      return const Success(null);
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  });

  // Evita que a confirmação assíncrona restaure detalhes excluídos.
  Future<Result<void>> _serializar(
    Future<Result<void>> Function() acao,
  ) {
    final proxima = _operacoes.then((_) => acao());
    _operacoes = proxima.then<void>((_) {});
    return proxima;
  }

  /// Sem os detalhes, a lista aparece do mesmo jeito, só sem descrição e com
  /// a hora do envio.
  Future<Map<String, DetalhesRelato>> _lerDetalhes() async {
    try {
      return await _detalhes.ler();
    } on CacheException {
      return {};
    }
  }

  Future<Result<void>> _alterar(
    void Function(Map<String, DetalhesRelato> detalhes) alteracao,
  ) => _serializar(() async {
    try {
      final detalhes = await _detalhes.ler();
      final excluidos = await _detalhes.lerExcluidos();
      alteracao(detalhes);
      detalhes.removeWhere((chave, _) => excluidos.contains(chave));
      // Os mais antigos saem primeiro, com o mesmo limite do registro (#28).
      final maisNovos = detalhes.entries.toList()
        ..sort((a, b) => b.value.relatadoEm.compareTo(a.value.relatadoEm));
      await _detalhes.gravar(
        Map.fromEntries(maisNovos.take(EnviosRepositoryImpl.limite)),
      );
      return const Success(null);
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  });
}
