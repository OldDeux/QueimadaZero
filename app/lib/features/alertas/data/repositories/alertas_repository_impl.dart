import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/alerta_proximidade.dart';
import '../../domain/entities/preferencias_alerta.dart';
import '../../domain/repositories/alertas_repository.dart';
import '../datasources/alertas_local_datasource.dart';

/// Implementação do [AlertasRepository] que converte exceções em falhas.
class AlertasRepositoryImpl implements AlertasRepository {
  const AlertasRepositoryImpl(this._local);

  /// Tamanho máximo do histórico. Os mais antigos saem primeiro.
  static const limiteHistorico = 100;

  final AlertasLocalDataSource _local;

  @override
  Future<Result<List<AlertaProximidade>>> listarAlertas() => _tentar(() async {
    final alertas = await _local.lerAlertas();
    return alertas..sort((a, b) => b.recebidoEm.compareTo(a.recebidoEm));
  });

  @override
  Future<Result<void>> salvarAlertas(List<AlertaProximidade> novos) =>
      _tentar(() async {
        final todos = [...novos, ...await _local.lerAlertas()]
          ..sort((a, b) => b.recebidoEm.compareTo(a.recebidoEm));
        await _local.gravarAlertas(todos.take(limiteHistorico).toList());
      });

  @override
  Future<Result<void>> marcarComoVisto(String focoId) => _tentar(() async {
    final alertas = await _local.lerAlertas();
    await _local.gravarAlertas([
      for (final alerta in alertas)
        alerta.focoId == focoId ? alerta.copyWith(visto: true) : alerta,
    ]);
  });

  @override
  Future<Result<PreferenciasAlerta>> lerPreferencias() =>
      _tentar(_local.lerPreferencias);

  @override
  Future<Result<void>> salvarPreferencias(PreferenciasAlerta preferencias) =>
      _tentar(() => _local.gravarPreferencias(preferencias));

  Future<Result<T>> _tentar<T>(Future<T> Function() acao) async {
    try {
      return Success(await acao());
    } on CacheException catch (e) {
      return Failed(CacheFailure(e.message));
    } catch (_) {
      return const Failed(UnexpectedFailure());
    }
  }
}
