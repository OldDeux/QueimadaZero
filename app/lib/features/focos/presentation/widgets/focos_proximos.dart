import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/async_value_view.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/prioridade_foco.dart';
import '../providers/focos_providers.dart';

/// Lista dos focos ativos perto da pessoa, com a fonte e a hora da
/// atualização.
///
/// Fica na tela inicial junto com o mapa (#11). É também o caminho
/// acessível para quem usa leitor de tela.
class FocosProximos extends ConsumerWidget {
  const FocosProximos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(focosAtivosProvider),
      onRetry: () => ref.invalidate(focosAtivosProvider),
      data: (focos) =>
          focos == null ? const SemLocalizacaoFocos() : _Lista(focos: focos),
    );
  }
}

class _Lista extends ConsumerWidget {
  const _Lista({required this.focos});

  final FocosAtivos focos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final area = ref.watch(areaBuscaProvider);
    final itens = ref.watch(priorizarFocosProvider)(focos);
    final raio = (area?.raioKm ?? AreaBusca.raioPadraoKm).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Semantics(
          header: true,
          child: Text('Focos perto de você', style: tema.textTheme.titleLarge),
        ),
        const SizedBox(height: 4),
        Text('Raio de $raio km, nas últimas 24 horas, por prioridade'),
        const SizedBox(height: 12),
        SituacaoFocos(focos: focos),
        const SizedBox(height: 8),
        if (itens.isEmpty)
          _Vazio(raio: raio)
        else
          for (final item in itens)
            _ItemFoco(
              foco: item.foco,
              distanciaKm: item.distanciaKm,
              prioridade: item.prioridade.nivel,
            ),
      ],
    );
  }
}

/// Fonte e hora dos dados. Quando o INPE falhou, avisa que os focos são os
/// da última consulta salva.
class SituacaoFocos extends StatelessWidget {
  const SituacaoFocos({super.key, required this.focos});

  final FocosAtivos focos;

  @override
  Widget build(BuildContext context) {
    final quando = Formatacao.dia(focos.atualizadoEm);
    if (!focos.doCache) {
      return Text(
        'Fonte: INPE · atualizado ${quando.toLowerCase()}',
        style: const TextStyle(color: AppColors.cinza, fontSize: 14),
      );
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: AppColors.laranjaEscuro),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Não foi possível atualizar. Mostrando os focos salvos '
              '(${quando.toLowerCase()}).',
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemFoco extends StatelessWidget {
  const _ItemFoco({
    required this.foco,
    required this.distanciaKm,
    required this.prioridade,
  });

  final Foco foco;
  final double distanciaKm;
  final NivelPrioridade prioridade;

  @override
  Widget build(BuildContext context) {
    final cor = switch (foco.risco) {
      NivelRisco.critico => AppColors.vermelho,
      NivelRisco.alto => AppColors.laranjaEscuro,
      NivelRisco.moderado => AppColors.laranja,
      NivelRisco.baixo || NivelRisco.desconhecido => AppColors.cinza,
    };
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Icon(Icons.local_fire_department, color: cor, size: 32),
        title: Text(foco.local ?? 'Município não informado'),
        subtitle: Text(
          '${Formatacao.distancia(distanciaKm)} · '
          'risco ${foco.risco.rotulo.toLowerCase()}\n'
          'Detectado ${Formatacao.dia(foco.detectadoEm).toLowerCase()}',
        ),
        isThreeLine: true,
        trailing: SeloPrioridade(nivel: prioridade),
      ),
    );
  }
}

/// Cor de cada nível de prioridade, a mesma na lista e no mapa.
Color corDaPrioridade(NivelPrioridade nivel) => switch (nivel) {
  NivelPrioridade.alta => AppColors.vermelho,
  NivelPrioridade.media => AppColors.laranjaEscuro,
  NivelPrioridade.baixa => const Color(0xFFEDEDED),
};

/// Selo com o nível de prioridade do foco, escrito e com cor.
class SeloPrioridade extends StatelessWidget {
  const SeloPrioridade({super.key, required this.nivel});

  final NivelPrioridade nivel;

  @override
  Widget build(BuildContext context) {
    final fundo = corDaPrioridade(nivel);
    final texto = nivel == NivelPrioridade.baixa
        ? AppColors.preto
        : AppColors.branco;
    return Semantics(
      label: 'Prioridade ${nivel.rotulo.toLowerCase()}',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Prioridade',
            style: TextStyle(color: AppColors.cinza, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: fundo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              nivel.rotulo,
              style: TextStyle(
                color: texto,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  const _Vazio({required this.raio});

  final int raio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: AppColors.verde,
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            'Nenhum foco de queimada num raio de $raio km nas últimas 24 horas.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Pede para ativar a localização, sem a qual não há focos para mostrar.
class SemLocalizacaoFocos extends StatelessWidget {
  const SemLocalizacaoFocos({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off_outlined, size: 48),
            const SizedBox(height: 12),
            Text(
              'Ative a localização para ver os focos perto de você.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.push(Rotas.permissaoLocalizacao),
              child: const Text('Ativar localização'),
            ),
          ],
        ),
      ),
    );
  }
}
