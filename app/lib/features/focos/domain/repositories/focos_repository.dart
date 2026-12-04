import '../../../../core/result.dart';
import '../entities/area_busca.dart';
import '../entities/focos_ativos.dart';

/// Contrato dos focos de queimada ativos.
abstract interface class FocosRepository {
  /// Focos detectados nas últimas horas dentro da [area].
  ///
  /// Quando a fonte falha, devolve a última busca salva da mesma área, com
  /// [FocosAtivos.doCache] ligado. Sem nada salvo, devolve a falha.
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area);
}

/// Leitura local opcional, sem chamar o INPE (#18).
abstract interface class FocosCacheRepository {
  Future<FocosAtivos?> lerCache(AreaBusca area);
}
