import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/usuario.dart';
import '../providers/usuario_providers.dart';

/// Tela de entrada (#9): pede só o nome, que é obrigatório.
///
/// Não tem senha nem conta na internet. O nome fica no celular e não vai
/// junto com os relatos, que continuam anônimos. Depois de entrar, o
/// roteador leva para a Home sozinho.
class EntrarPage extends ConsumerStatefulWidget {
  const EntrarPage({super.key});

  @override
  ConsumerState<EntrarPage> createState() => _EntrarPageState();
}

class _EntrarPageState extends ConsumerState<EntrarPage> {
  final _nome = TextEditingController();
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() => _salvando = true);
    final resultado = await ref
        .read(usuarioProvider.notifier)
        .entrar(_nome.text);
    if (!mounted) return;
    setState(() {
      _salvando = false;
      _erro = switch (resultado) {
        Failed(:final failure) => failure.message,
        Success() => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Marca(),
              const SizedBox(height: 32),
              Semantics(
                header: true,
                child: Text(
                  'Como podemos te chamar?',
                  style: textos.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Para usar o app, precisamos só do seu nome.',
                style: textos.bodyLarge?.copyWith(color: AppColors.cinza),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nome,
                enabled: !_salvando,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Usuario.tamanhoMaximo),
                ],
                style: textos.titleMedium,
                onChanged: (_) {
                  if (_erro != null) setState(() => _erro = null);
                },
                onSubmitted: (_) => _entrar(),
                decoration: InputDecoration(
                  labelText: 'Seu nome',
                  errorText: _erro,
                  filled: true,
                  fillColor: AppColors.branco,
                  prefixIcon: const Icon(Icons.person_outline),
                  // Borda preta grossa: alto contraste, fácil de ver no sol.
                  enabledBorder: _borda(AppColors.preto),
                  focusedBorder: _borda(AppColors.laranjaEscuro),
                  errorBorder: _borda(AppColors.vermelho),
                  focusedErrorBorder: _borda(AppColors.vermelho),
                  disabledBorder: _borda(AppColors.cinza),
                ),
              ),
              const SizedBox(height: 24),
              const _Item(
                icone: Icons.phone_android,
                texto: 'Seu nome fica salvo só neste celular',
              ),
              const _Item(
                icone: Icons.visibility_off_outlined,
                texto: 'Os relatos de fumaça continuam anônimos',
              ),
              const _Item(
                icone: Icons.tune,
                texto: 'Você pode sair quando quiser nas configurações',
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _salvando ? null : _entrar,
                icon: _salvando
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.branco,
                        ),
                      )
                    : const Icon(Icons.arrow_forward),
                label: const Text('Entrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static OutlineInputBorder _borda(Color cor) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: cor, width: 2),
  );
}

/// Logo e nome do app: "Queimada" em preto e "Zero" em laranja.
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'QueimadaZero',
      excludeSemantics: true,
      child: Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.laranja,
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Icon(
                Icons.local_fire_department_outlined,
                color: AppColors.branco,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text.rich(
              const TextSpan(
                children: [
                  TextSpan(text: 'Queimada'),
                  TextSpan(
                    text: 'Zero',
                    style: TextStyle(color: AppColors.laranjaEscuro),
                  ),
                ],
              ),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F1EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: AppColors.laranjaEscuro),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
