import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../qualidade_ar/presentation/widgets/card_qualidade_ar.dart';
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

/// Tela inicial (Home): qualidade do ar da cidade (#10), focos perto da
/// pessoa, no mapa (#11) ou em lista, e o botão "Estou vendo fumaça".
///
/// A lista continua disponível porque é o caminho acessível para quem usa
/// leitor de tela e mostra os detalhes de todos os focos de uma vez.
///
/// O alerta de proximidade fica a 2 toques pelo sino do topo: o sino abre os
/// alertas, e tocar no alerta abre o foco.
class MapaPage extends ConsumerWidget {
  const MapaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visualizacao = ref.watch(visualizacaoFocosProvider);
    return Scaffold(
      appBar: AppBar(title: const _Marca(), actions: const [AcoesTopo()]),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: CardQualidadeAr(),
            ),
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
                icon: const Icon(Icons.local_fire_department_outlined),
                label: const Text('Estou vendo fumaça'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo e nome do app, como no protótipo: "Queimada" em preto e "Zero" em
/// laranja.
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).appBarTheme.titleTextStyle;
    // Em celular estreito, o logo e o nome encolhem em vez de cortar.
    return Semantics(
      label: 'QueimadaZero',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.laranja,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.local_fire_department_outlined,
                  color: AppColors.branco,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Queimada'),
                  TextSpan(
                    text: 'Zero',
                    style: TextStyle(
                      color: AppColors.laranjaEscuro,
                      fontWeight: estilo?.fontWeight,
                    ),
                  ),
                ],
              ),
              style: estilo,
            ),
          ],
        ),
      ),
    );
  }
}
