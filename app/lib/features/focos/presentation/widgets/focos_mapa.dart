import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../domain/entities/foco.dart';
import '../providers/focos_providers.dart';

/// Cor de cada nível de risco.
Color corDoRisco(NivelRisco risco) => switch (risco) {
      NivelRisco.baixo => Colors.amber,
      NivelRisco.moderado => Colors.orange,
      NivelRisco.alto => Colors.deepOrange,
      NivelRisco.critico => Colors.red.shade900,
      NivelRisco.desconhecido => Colors.grey,
    };

/// Peso do foco no mapa de calor: quanto maior o risco, mais intenso.
double pesoDoRisco(NivelRisco risco) => switch (risco) {
      NivelRisco.baixo => 0.3,
      NivelRisco.moderado => 0.5,
      NivelRisco.alto => 0.8,
      NivelRisco.critico => 1.0,
      NivelRisco.desconhecido => 0.2,
    };

/// Mapa com mapa de calor e marcadores agrupados dos focos ativos.
class FocosMapa extends ConsumerWidget {
  const FocosMapa({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focosAsync = ref.watch(focosAtivosProvider);
    final posicao = ref.watch(posicaoProvider).value;

    return focosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Não foi possível carregar os focos.'),
            TextButton(
              onPressed: () => ref.invalidate(focosAtivosProvider),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
      data: (ativos) {
        if (ativos == null || posicao == null) {
          return const Center(
            child: Text('Ative a localização para ver os focos.'),
          );
        }
        final focos = ativos.focos;
        final centro = LatLng(posicao.latitude, posicao.longitude);

        return FlutterMap(
          options: MapOptions(initialCenter: centro, initialZoom: 9),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'queimada_zero',
            ),
            if (focos.isNotEmpty)
              HeatMapLayer(
                heatMapDataSource: InMemoryHeatMapDataSource(
                  data: [
                    for (final f in focos)
                      WeightedLatLng(
                        LatLng(f.latitude, f.longitude),
                        pesoDoRisco(f.risco),
                      ),
                  ],
                ),
                heatMapOptions: HeatMapOptions(
                  gradient: {
                    0.25: Colors.orange,
                    0.6: Colors.deepOrange,
                    1.0: Colors.red,
                  },
                  minOpacity: 0.2,
                ),
              ),
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 45,
                size: const Size(40, 40),
                markers: [
                  for (final f in focos)
                    Marker(
                      point: LatLng(f.latitude, f.longitude),
                      width: 36,
                      height: 36,
                      child: GestureDetector(
                        onTap: () => _mostrarDetalhes(context, f),
                        child: Icon(
                          Icons.local_fire_department,
                          color: corDoRisco(f.risco),
                          size: 32,
                        ),
                      ),
                    ),
                ],
                builder: (context, markers) => CircleAvatar(
                  backgroundColor: Colors.deepOrange,
                  child: Text(
                    '${markers.length}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: centro,
                  width: 20,
                  height: 20,
                  child: const Icon(Icons.my_location, color: Colors.blue),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _mostrarDetalhes(BuildContext context, Foco f) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ListTile(
        leading: Icon(Icons.local_fire_department, color: corDoRisco(f.risco)),
        title: Text(f.local ?? 'Foco de queimada'),
        subtitle: Text('Risco: ${f.risco.rotulo}'),
      ),
    );
  }
}