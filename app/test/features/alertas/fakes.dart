import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/alertas/data/datasources/alertas_local_datasource.dart';
import 'package:queimada_zero/features/alertas/domain/entities/alerta_proximidade.dart';
import 'package:queimada_zero/features/alertas/domain/entities/preferencias_alerta.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/focos_ativos.dart';
import 'package:queimada_zero/features/focos/domain/repositories/focos_repository.dart';

/// Ponto de referência: o mesmo da [posicaoDeTeste] da localização.
const latitudeBase = -12.97111;
const longitudeBase = -38.51083;

/// Foco a cerca de 3,2 km ao norte do ponto de referência.
final focoPerto = Foco(
  id: 'perto',
  latitude: -12.94233,
  longitude: longitudeBase,
  risco: NivelRisco.critico,
  detectadoEm: DateTime(2026, 11, 30, 14, 10),
  local: 'Parque da Cidade',
);

/// Foco a cerca de 7,5 km a leste.
final focoMedio = Foco(
  id: 'medio',
  latitude: latitudeBase,
  longitude: -38.44169,
  risco: NivelRisco.moderado,
  detectadoEm: DateTime(2026, 11, 30, 12),
);

/// Foco a cerca de 25 km ao sul, fora do raio de alerta.
final focoLonge = Foco(
  id: 'longe',
  latitude: -13.19591,
  longitude: longitudeBase,
  risco: NivelRisco.alto,
  detectadoEm: DateTime(2026, 11, 30, 9),
);

/// Histórico e preferências guardados em memória.
class AlertasEmMemoria implements AlertasLocalDataSource {
  List<AlertaProximidade> alertas = [];
  PreferenciasAlerta preferencias = const PreferenciasAlerta();

  @override
  Future<List<AlertaProximidade>> lerAlertas() async => [...alertas];

  @override
  Future<void> gravarAlertas(List<AlertaProximidade> alertas) async {
    this.alertas = [...alertas];
  }

  @override
  Future<PreferenciasAlerta> lerPreferencias() async => preferencias;

  @override
  Future<void> gravarPreferencias(PreferenciasAlerta preferencias) async {
    this.preferencias = preferencias;
  }
}

class FocosFake implements FocosRepository {
  FocosFake(this.focos);

  List<Foco> focos;

  @override
  Future<Result<FocosAtivos>> listarFocosAtivos(AreaBusca area) async =>
      Success(FocosAtivos(focos: focos, atualizadoEm: DateTime(2026, 11, 30)));
}
