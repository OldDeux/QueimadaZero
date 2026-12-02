import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/fila_relatos_providers.dart';

/// Mantém o envio da fila (#29) ligado enquanto o app está aberto, em
/// qualquer tela.
class OuvinteFilaRelatos extends ConsumerWidget {
  const OuvinteFilaRelatos({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(enviadorFilaProvider, (_, _) {});
    return child;
  }
}
