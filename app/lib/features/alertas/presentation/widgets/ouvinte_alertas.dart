import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/rotas.dart';
import '../../domain/entities/preferencias_alerta.dart';
import '../providers/alertas_providers.dart';

/// Fica em volta de todo o app e abre o alerta quando surge um foco perto,
/// em qualquer tela, com som e vibração conforme as configurações.
///
/// Com o app fechado, quem avisa é a notificação da issue #22.
class OuvinteAlertas extends ConsumerWidget {
  const OuvinteAlertas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(monitorProximidadeProvider, (_, alerta) {
      if (alerta == null) return;
      final preferencias =
          ref.read(preferenciasAlertaProvider).value ??
          const PreferenciasAlerta();
      if (preferencias.vibracao) HapticFeedback.vibrate();
      if (preferencias.som) SystemSound.play(SystemSoundType.alert);
      ref.read(routerProvider).push(Rotas.alerta(alerta.focoId));
    });
    // Carrega as preferências antes do primeiro alerta.
    ref.watch(preferenciasAlertaProvider);
    return child;
  }
}
