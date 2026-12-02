import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/features/focos/data/datasources/focos_local_datasource.dart';
import 'package:queimada_zero/features/focos/data/datasources/focos_remote_datasource.dart';
import 'package:queimada_zero/features/focos/data/datasources/vento_remote_datasource.dart';
import 'package:queimada_zero/features/focos/domain/entities/area_busca.dart';
import 'package:queimada_zero/features/focos/domain/entities/foco.dart';
import 'package:queimada_zero/features/focos/domain/entities/vento.dart';

/// Hora fixa das consultas nos testes.
final agoraDeTeste = DateTime.utc(2026, 11, 30, 17);

/// Área em volta do centro de Salvador, o mesmo ponto da localização.
const areaDeTeste = AreaBusca(latitude: -12.95, longitude: -38.5);

Foco focoDeTeste({
  String id = 'foco',
  double latitude = -12.94233,
  double longitude = -38.51083,
  Duration idade = const Duration(hours: 1),
  NivelRisco risco = NivelRisco.alto,
  String? local = 'Salvador, BA',
  OcupacaoSolo ocupacao = OcupacaoSolo.desconhecida,
}) {
  return Foco(
    id: id,
    latitude: latitude,
    longitude: longitude,
    risco: risco,
    detectadoEm: agoraDeTeste.subtract(idade),
    local: local,
    ocupacao: ocupacao,
  );
}

/// Um foco do GeoJSON do INPE, com os campos que o app usa.
Map<String, dynamic> featureInpe({
  String id = '31311616-9cb9-358e-aacc-aa0fbcfa4e49',
  double latitude = -12.88946,
  double longitude = -38.33707,
  String dataHora = '2026-11-30T15:32:00Z',
  Object? risco = 0.86,
  String municipio = 'LAURO DE FREITAS',
  String estado = 'BAHIA',
  Object? vegetacao = 'Agricultura e diversos',
}) {
  return {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [longitude, latitude],
    },
    'properties': {
      'foco_id': id,
      'latitude': latitude,
      'longitude': longitude,
      'data_hora_gmt': dataHora,
      'satelite': 'NOAA-21',
      'municipio': municipio,
      'estado': estado,
      'risco_fogo': risco,
      'vegetacao': vegetacao,
    },
  };
}

/// INPE de mentira: devolve [focos] ou lança [erro].
class RemotoFake implements FocosRemoteDataSource {
  RemotoFake({this.focos = const [], this.erro});

  List<Foco> focos;
  AppException? erro;
  final areas = <AreaBusca>[];

  @override
  Future<List<Foco>> buscarFocos(AreaBusca area) async {
    areas.add(area);
    if (erro case final erro?) throw erro;
    return focos;
  }
}

/// Cache guardado em memória.
class LocalFake implements FocosLocalDataSource {
  FocosSalvos? salva;
  bool falhar = false;

  @override
  Future<FocosSalvos?> lerUltimaBusca() async {
    if (falhar) throw const CacheException();
    return salva;
  }

  @override
  Future<void> salvarBusca(FocosSalvos busca) async {
    if (falhar) throw const CacheException();
    salva = busca;
  }
}

/// Previsão do vento de mentira: devolve [vento] ou lança [erro].
class VentoFake implements VentoRemoteDataSource {
  VentoFake({this.vento, this.erro});

  Vento? vento;
  AppException? erro;

  @override
  Future<Vento> buscarVento(AreaBusca area) async {
    if (erro case final erro?) throw erro;
    return vento!;
  }
}
