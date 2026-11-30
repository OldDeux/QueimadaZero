import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/acoes_topo.dart';
import '../../../../core/router/rotas.dart';
import '../../../focos/presentation/widgets/focos_proximos.dart';

/// Tela inicial: focos perto da pessoa e o botão "Estou vendo fumaça".
class MapaPage extends StatelessWidget {
  const MapaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QueimadaZero'),
        actions: const [AcoesTopo()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // O mapa de focos (#11) entra aqui.
            const Expanded(child: FocosProximos()),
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
