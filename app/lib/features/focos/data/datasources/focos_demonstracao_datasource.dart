import '../../domain/entities/foco.dart';

/// Focos de exemplo, para demonstrar o alerta sem depender de um foco real
/// perto de quem testa.
///
/// Só é usada quando o app é gerado com
/// `--dart-define=FOCOS_DEMONSTRACAO=true`. Os focos ficam em volta do
/// centro de Salvador, a 3,2 km, 7,5 km e 25 km do ponto de referência.
class FocosDemonstracaoDataSource {
  const FocosDemonstracaoDataSource();

  static const ativa = bool.fromEnvironment('FOCOS_DEMONSTRACAO');

  Future<List<Foco>> carregar() async {
    final agora = DateTime.now();
    return [
      Foco(
        id: 'demo-1',
        latitude: -12.94233,
        longitude: -38.51083,
        risco: NivelRisco.critico,
        detectadoEm: agora.subtract(const Duration(minutes: 12)),
        local: 'Perto do Parque da Cidade',
        ocupacao: OcupacaoSolo.urbana,
      ),
      Foco(
        id: 'demo-2',
        latitude: -12.97111,
        longitude: -38.44169,
        risco: NivelRisco.moderado,
        detectadoEm: agora.subtract(const Duration(hours: 2)),
        local: 'Vila Nova',
        ocupacao: OcupacaoSolo.rural,
      ),
      Foco(
        id: 'demo-3',
        latitude: -13.19591,
        longitude: -38.51083,
        risco: NivelRisco.alto,
        detectadoEm: agora.subtract(const Duration(hours: 5)),
        ocupacao: OcupacaoSolo.vegetacaoNativa,
      ),
    ];
  }
}
