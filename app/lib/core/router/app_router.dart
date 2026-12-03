import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alertas/presentation/pages/alerta_proximidade_page.dart';
import '../../features/alertas/presentation/pages/alertas_page.dart';
import '../../features/configuracoes/presentation/pages/configuracoes_page.dart';
import '../../features/denuncia/presentation/pages/meus_relatos_page.dart';
import '../../features/denuncia/presentation/pages/relatar_page.dart';
import '../../features/dicas/presentation/pages/dicas_page.dart';
import '../../features/focos/presentation/pages/mapa_page.dart';
import '../../features/localizacao/presentation/pages/permissao_localizacao_page.dart';
import '../../features/qualidade_ar/presentation/pages/qualidade_ar_page.dart';
import '../../features/usuario/presentation/pages/entrar_page.dart';
import '../../features/usuario/presentation/providers/usuario_providers.dart';
import '../presentation/app_shell.dart';
import 'rotas.dart';

/// Navegação do app. O mapa do fluxo está em `docs/navegacao.md`.
final routerProvider = Provider<GoRouter>((ref) {
  // Avisa o roteador quando a pessoa entra ou sai, para ele refazer o
  // redirect abaixo.
  final mudouUsuario = ValueNotifier(0);
  ref.listen(usuarioProvider, (_, _) => mudouUsuario.value++);

  final router = GoRouter(
    initialLocation: Rotas.mapa,
    refreshListenable: mudouUsuario,
    // Sem nome, só a tela de entrada abre (#9). Depois de entrar, ela não
    // aparece mais.
    redirect: (context, state) {
      final usuario = ref.read(usuarioProvider);
      if (!usuario.hasValue) return null; // Ainda lendo o nome salvo.
      final entrou = usuario.value != null;
      final naEntrada = state.matchedLocation == Rotas.entrar;
      if (!entrou && !naEntrada) return Rotas.entrar;
      if (entrou && naEntrada) return Rotas.mapa;
      return null;
    },
    routes: [
      GoRoute(
        path: Rotas.entrar,
        builder: (context, state) => const EntrarPage(),
      ),
      // Menu inferior com 4 abas. Cada aba guarda a própria pilha de telas.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.mapa,
                builder: (context, state) => const MapaPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.relatos,
                builder: (context, state) => const MeusRelatosPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.qualidadeAr,
                builder: (context, state) => const QualidadeArPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Rotas.dicas,
                builder: (context, state) => const DicasPage(),
              ),
            ],
          ),
        ],
      ),
      // Telas por cima do menu.
      GoRoute(
        path: Rotas.relatar,
        builder: (context, state) => const RelatarPage(),
      ),
      GoRoute(
        path: Rotas.alertas,
        builder: (context, state) => const AlertasPage(),
      ),
      GoRoute(
        path: Rotas.configuracoes,
        builder: (context, state) => const ConfiguracoesPage(),
      ),
      GoRoute(
        path: Rotas.permissaoLocalizacao,
        builder: (context, state) => const PermissaoLocalizacaoPage(),
      ),
      GoRoute(
        path: Rotas.alertaProximidade,
        builder: (context, state) =>
            AlertaProximidadePage(focoId: state.pathParameters['focoId']!),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    mudouUsuario.dispose();
  });
  return router;
});
