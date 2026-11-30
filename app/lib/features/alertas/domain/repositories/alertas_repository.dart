import '../../../../core/result.dart';
import '../entities/alerta_proximidade.dart';
import '../entities/preferencias_alerta.dart';

/// Histórico de alertas e preferências de som e vibração, salvos no celular.
abstract interface class AlertasRepository {
  /// Alertas recebidos, do mais novo para o mais antigo.
  Future<Result<List<AlertaProximidade>>> listarAlertas();

  /// Acrescenta [novos] ao histórico.
  Future<Result<void>> salvarAlertas(List<AlertaProximidade> novos);

  Future<Result<void>> marcarComoVisto(String focoId);

  Future<Result<PreferenciasAlerta>> lerPreferencias();

  Future<Result<void>> salvarPreferencias(PreferenciasAlerta preferencias);
}
