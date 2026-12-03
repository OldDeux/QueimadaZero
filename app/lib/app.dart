import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/alertas/presentation/widgets/ouvinte_alertas.dart';
import 'features/denuncia/presentation/widgets/ouvinte_fila_relatos.dart';
import 'features/usuario/presentation/providers/usuario_providers.dart';

class QueimadaZeroApp extends ConsumerWidget {
  const QueimadaZeroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Enquanto lê o nome salvo, mostra só o fundo. Assim não pisca a Home
    // para quem ainda não entrou, nem a entrada para quem já entrou.
    final carregandoUsuario = !ref.watch(usuarioProvider).hasValue;

    return MaterialApp.router(
      title: 'QueimadaZero',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      // O app usa só o tema claro: é o de maior contraste sob o sol.
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(routerProvider),
      // Abre o alerta de proximidade por cima de qualquer tela.
      // Também mantém a fila de relatos (#29) enviando em segundo plano.
      builder: (context, child) => carregandoUsuario
          ? const ColoredBox(color: AppColors.fundo)
          : OuvinteFilaRelatos(child: OuvinteAlertas(child: child!)),
    );
  }
}
