import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result.dart';
import '../../domain/entities/identificador_relato.dart';
import '../../domain/entities/relato_pendente.dart';
import '../../domain/repositories/fila_relatos_repository.dart';
import '../datasources/fila_relatos_local_datasource.dart';

/// [FilaRelatosRepository] guardado no celular.
class FilaRelatosRepositoryImpl implements FilaRelatosRepository {
  const FilaRelatosRepositoryImpl(this._local);

  final FilaRelatosLocalDataSource _local;

  /// Quantos relatos cabem na fila. Cada foto tem até 500 KB (#27), e o
  /// armazenamento do navegador guarda só uns 5 MB.
  static const limite = 6;

  @override
  Future<Result<List<RelatoPendente>>> listar() => _tentar(_local.ler);

  @override
  Future<Result<void>> salvar(RelatoPendente relato) async {
    final List<RelatoPendente> fila;
    try {
      fila = await _local.ler();
    } on CacheException {
      return const Failed(CacheFailure());
    }
    final posicao = fila.indexWhere((item) => item.id == relato.id);
    if (posicao >= 0) {
      fila[posicao] = relato;
    } else if (fila.length >= limite) {
      return const Failed(FilaCheiaFailure());
    } else {
      fila.add(relato);
    }
    return _tentar(() => _local.gravar(fila));
  }

  @override
  Future<Result<void>> remover(IdentificadorRelato id) => _tentar(() async {
    final fila = await _local.ler();
    await _local.gravar(fila.where((item) => item.id != id).toList());
  });

  Future<Result<T>> _tentar<T>(Future<T> Function() acao) async {
    try {
      return Success(await acao());
    } on CacheException {
      return const Failed(CacheFailure());
    }
  }
}
