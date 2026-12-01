import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/router/rotas.dart';
import '../widgets/focos_mapa.dart';
import '../widgets/focos_proximos.dart';

/// Como os focos aparecem na tela inicial.
enum VisualizacaoFocos { mapa, lista }

/// Mapa ou lista. Fica guardado enquanto o app está aberto, para não voltar
/// ao mapa a cada troca de aba.
final visualizacaoFocosProvider =
    NotifierProvider<VisualizacaoFocosNotifier, VisualizacaoFocos>(
      VisualizacaoFocosNotifier.new,
    );

class VisualizacaoFocosNotifier extends Notifier<VisualizacaoFocos> {
  @override
  VisualizacaoFocos build() => VisualizacaoFocos.mapa;

  void mostrar(VisualizacaoFocos visualizacao) => state = visualizacao;
}

/// Tela inicial: focos perto da pessoa, no mapa (#11) ou em lista, e o botão
/// "Estou vendo fumaça".
///
/// A lista continua disponível porque é o caminho acessível para quem usa
/// leitor de tela e mostra os detalhes de todos os focos de uma vez.
class MapaPage extends ConsumerWidget {
  const MapaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visualizacao = ref.watch(visualizacaoFocosProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('QueimadaZero'),
        actions: const [AcoesTopo()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<VisualizacaoFocos>(
                  segments: const [
                    ButtonSegment(
                      value: VisualizacaoFocos.mapa,
                      icon: Icon(Icons.map_outlined),
                      label: Text('Mapa'),
                    ),
                    ButtonSegment(
                      value: VisualizacaoFocos.lista,
                      icon: Icon(Icons.list),
                      label: Text('Lista'),
                    ),
                  ],
                  selected: {visualizacao},
                  onSelectionChanged: (selecao) => ref
                      .read(visualizacaoFocosProvider.notifier)
                      .mostrar(selecao.single),
                ),
              ),
            ),
            Expanded(
              child: switch (visualizacao) {
                VisualizacaoFocos.mapa => const FocosMapa(),
                VisualizacaoFocos.lista => const FocosProximos(),
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: () => context.push(Rotas.relatar),
                icon: const Icon(Icons.local_fire_department),
                label: const Text('Estou vendo fumaça'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
