import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/presentation/async_value_view.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/router/rotas.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../denuncia/domain/entities/relato_fumaca.dart';
import '../../../denuncia/presentation/providers/relatos_providers.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/prioridade_foco.dart';
import '../../domain/entities/vento.dart';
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
    final distanciaAte = ref.watch(distanciaAtePessoaProvider);
    final semFoco = [...?ref.watch(relatosAgrupadosProvider).value?.semFoco]
      ..sort(
        (a, b) => distanciaAte(
          a.latitude,
          a.longitude,
        ).compareTo(distanciaAte(b.latitude, b.longitude)),
      );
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
              distancia: rotuloDistancia(item),
              prioridade: item.prioridade.nivel,
              relatos: item.relatos,
            ),
        if (semFoco.isNotEmpty) ...[
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              'Fumaça relatada sem foco do satélite',
              style: tema.textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pessoas viram fumaça, mas o INPE ainda não detectou fogo perto.',
          ),
          for (final grupo in semFoco)
            ItemFumacaRelatada(
              grupo: grupo,
              distanciaKm: distanciaAte(grupo.latitude, grupo.longitude),
            ),
        ],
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
          Icon(
            focos.atualizando ? Icons.sync : Icons.wifi_off,
            color: AppColors.laranjaEscuro,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              focos.atualizando
                  ? 'Atualizando. Mostrando os focos salvos (${quando.toLowerCase()}).'
                  : 'Não foi possível atualizar. Mostrando os focos salvos '
                        '(${quando.toLowerCase()}).'
                        '${_estimativa(focos.vento)}',
            ),
          ),
        ],
      ),
    );
  }
}

/// Avisa que a fumaça está estimada pelo vento salvo (#25).
String _estimativa(Vento? vento) => vento == null || vento.velocidadeKmh <= 0
    ? ''
    : ' A fumaça foi estimada pelo vento de '
          '${vento.velocidadeKmh.round()} km/h vindo do ${vento.origem} '
          '(Open-Meteo).';

class _ItemFoco extends StatelessWidget {
  const _ItemFoco({
    required this.foco,
    required this.distancia,
    required this.prioridade,
    required this.relatos,
  });

  final Foco foco;
  final String distancia;
  final NivelPrioridade prioridade;
  final int relatos;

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
          '$distancia · '
          'risco ${foco.risco.rotulo.toLowerCase()}\n'
          'Detectado ${Formatacao.dia(foco.detectadoEm).toLowerCase()}'
          '${relatos > 0 ? '\n${rotuloRelatos(relatos)} de fumaça' : ''}',
        ),
        isThreeLine: true,
        trailing: SeloPrioridade(nivel: prioridade),
      ),
    );
  }
}

/// Distância até o foco ou, quando o INPE não atualizou, até a fumaça
/// estimada pelo vento (#25).
String rotuloDistancia(FocoPriorizado item) => item.estimado
    ? 'fumaça estimada a ${Formatacao.distancia(item.distanciaKm)}'
    : Formatacao.distancia(item.distanciaKm);

/// "1 relato", "3 relatos".
String rotuloRelatos(int quantidade) =>
    quantidade == 1 ? '1 relato' : '$quantidade relatos';

/// Grupo de relatos de fumaça sem foco do INPE por perto (#24).
class ItemFumacaRelatada extends StatelessWidget {
  const ItemFumacaRelatada({
    super.key,
    required this.grupo,
    required this.distanciaKm,
  });

  final GrupoRelatos grupo;
  final double distanciaKm;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: const Icon(
          Icons.cloud_outlined,
          color: AppColors.cinza,
          size: 32,
        ),
        title: Text('${rotuloRelatos(grupo.quantidade)} de fumaça'),
        subtitle: Text(
          '${Formatacao.distancia(distanciaKm)} · último '
          '${Formatacao.dia(grupo.ultimoEm).toLowerCase()}',
        ),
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
    // Rola em tela baixa (celular deitado), já que o card de qualidade do ar
    // divide a Home com o mapa.
    return Center(
      child: SingleChildScrollView(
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
