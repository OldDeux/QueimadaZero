import '../../../../core/result.dart';
import '../../../focos/domain/entities/area_busca.dart';
import '../../domain/entities/relato_fumaca.dart';
import '../../domain/repositories/relatos_repository.dart';

/// Relatos de exemplo em volta dos focos de demonstração, para ver o
/// agrupamento (#24) antes de existir a fonte real no Firestore (#26).
///
/// Só é usado com `--dart-define=FOCOS_DEMONSTRACAO=true`:
///
/// * 3 relatos perto do foco do Parque da Cidade, que viram um só grupo;
/// * 2 relatos no Centro Administrativo, longe de qualquer foco: fumaça que
///   o satélite ainda não viu.
class RelatosDemonstracaoRepository implements RelatosRepository {
  const RelatosDemonstracaoRepository();

  @override
  Future<Result<List<RelatoFumaca>>> listarRelatos(AreaBusca area) async {
    final agora = DateTime.now();
    RelatoFumaca relato(String id, double lat, double lng, int minutos) =>
        RelatoFumaca(
          id: id,
          latitude: lat,
          longitude: lng,
          enviadoEm: agora.subtract(Duration(minutes: minutos)),
        );
    return Success([
      relato('demo-relato-1', -12.9500, -38.5050, 50),
      relato('demo-relato-2', -12.9460, -38.5130, 35),
      relato('demo-relato-3', -12.9540, -38.5000, 10),
      relato('demo-relato-4', -12.9000, -38.4000, 40),
      relato('demo-relato-5', -12.9030, -38.4060, 15),
    ]);
  }
}
