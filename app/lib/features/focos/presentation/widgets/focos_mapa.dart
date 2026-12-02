import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_heatmap/flutter_map_heatmap.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/presentation/async_value_view.dart';
import '../../../../core/presentation/formatacao.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../denuncia/domain/entities/relato_fumaca.dart';
import '../../../denuncia/presentation/providers/relatos_providers.dart';
import '../../../localizacao/presentation/providers/localizacao_providers.dart';
import '../../data/datasources/mapa_salvo.dart';
import '../../domain/entities/area_busca.dart';
import '../../domain/entities/focos_ativos.dart';
import '../../domain/entities/foco.dart';
import '../../domain/entities/prioridade_foco.dart';
import '../providers/focos_providers.dart';
import 'focos_proximos.dart';

/// Peso do foco no mapa de calor: quanto maior o risco, mais intenso.
double pesoDoRisco(NivelRisco risco) => switch (risco) {
  NivelRisco.baixo => 0.3,
  NivelRisco.moderado => 0.5,
  NivelRisco.alto => 0.8,
  NivelRisco.critico => 1.0,
  NivelRisco.desconhecido => 0.2,
};

/// Endereço dos mapas do OpenStreetMap. A política de uso pede o crédito na
/// tela e a identificação do app ([userAgentPackageName]).
const urlMapaBase = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const userAgentPackageName = 'com.example.queimada_zero';

/// Onde ficam guardados os pedaços do mapa já vistos (#19). O `main` abre
/// e passa por override; sem ele, o mapa só funciona com internet.
final mapaSalvoProvider = Provider<CacheStore?>((ref) => null);

/// Fonte dos quadrinhos do mapa. Nos testes, troque por uma que não acessa
/// a rede.
final tileProviderProvider = Provider<TileProvider>((ref) {
  final store = ref.watch(mapaSalvoProvider);
  return store == null
      ? NetworkTileProvider()
      : tileProviderComMapaSalvo(store);
});

/// Mapa dos focos ativos (#11): mapa de calor e marcadores agrupados,
/// coloridos pela prioridade (#23).
///
/// Usa os mesmos estados da lista ([FocosProximos]): carregando, erro,
/// focos salvos e localização desligada.
class FocosMapa extends ConsumerWidget {
  const FocosMapa({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(focosAtivosProvider),
      onRetry: () => ref.invalidate(focosAtivosProvider),
      data: (ativos) =>
          ativos == null ? const SemLocalizacaoFocos() : _Mapa(ativos: ativos),
    );
  }
}

class _Mapa extends ConsumerWidget {
  const _Mapa({required this.ativos});

  final FocosAtivos ativos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posicao = ref.watch(posicaoProvider).value;
    final area = ref.watch(areaBuscaProvider);
    final centro = posicao != null
        ? LatLng(posicao.latitude, posicao.longitude)
        : LatLng(area?.latitude ?? 0, area?.longitude ?? 0);
    final itens = ref.watch(priorizarFocosProvider)(ativos);
    final distanciaAte = ref.watch(distanciaAtePessoaProvider);
    final semFoco = ref.watch(relatosAgrupadosProvider).value?.semFoco ?? [];
    final raio = (area?.raioKm ?? AreaBusca.raioPadraoKm).round();
    final fumaca = ref.watch(fumacaEstimadaProvider).values;

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: centro,
            initialZoom: 9.5,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: urlMapaBase,
              userAgentPackageName: userAgentPackageName,
              tileProvider: ref.watch(tileProviderProvider),
            ),
            // Para onde o vento levou a fumaça quando o INPE não atualizou
            // (#25): uma faixa do foco até a ponta estimada.
            if (fumaca.isNotEmpty)
              PolylineLayer(
                polylines: [
                  for (final estimada in fumaca)
                    Polyline(
                      points: [
                        LatLng(estimada.foco.latitude, estimada.foco.longitude),
                        LatLng(estimada.latitude, estimada.longitude),
                      ],
                      strokeWidth: 14,
                      color: AppColors.cinza.withValues(alpha: 0.45),
                      strokeCap: StrokeCap.round,
                    ),
                ],
              ),
            if (itens.isNotEmpty)
              HeatMapLayer(
                heatMapDataSource: InMemoryHeatMapDataSource(
                  data: [
                    for (final item in itens)
                      WeightedLatLng(
                        LatLng(item.foco.latitude, item.foco.longitude),
                        pesoDoRisco(item.foco.risco),
                      ),
                  ],
                ),
                heatMapOptions: HeatMapOptions(
                  gradient: _gradienteMapaDeCalor,
                  minOpacity: 0.2,
                ),
              ),
            MarkerClusterLayerWidget(
              options: MarkerClusterLayerOptions(
                maxClusterRadius: 45,
                size: const Size(44, 44),
                markers: [
                  for (final item in itens)
                    Marker(
                      point: LatLng(item.foco.latitude, item.foco.longitude),
                      width: 48,
                      height: 48,
                      child: _MarcadorFoco(item: item),
                    ),
                ],
                builder: (context, markers) => Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.laranjaEscuro,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.branco, width: 2),
                  ),
                  child: Text(
                    '${markers.length}',
                    style: const TextStyle(
                      color: AppColors.branco,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            // Fumaça que só as pessoas viram (#24). Os relatos ligados a um
            // foco não ganham marcador próprio: aparecem no foco.
            MarkerLayer(
              markers: [
                for (final grupo in semFoco)
                  Marker(
                    point: LatLng(grupo.latitude, grupo.longitude),
                    width: 48,
                    height: 48,
                    child: _MarcadorFumaca(
                      grupo: grupo,
                      distanciaKm: distanciaAte(
                        grupo.latitude,
                        grupo.longitude,
                      ),
                    ),
                  ),
              ],
            ),
            if (posicao != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: centro,
                    width: 24,
                    height: 24,
                    child: const Icon(
                      Icons.my_location,
                      color: AppColors.preto,
                      semanticLabel: 'Você está aqui',
                    ),
                  ),
                ],
              ),
            const _CreditoMapa(),
          ],
        ),
        Positioned(
          top: 12,
          left: 12,
          right: 12,
          child: Material(
            color: AppColors.fundo,
            elevation: 2,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SituacaoFocos(focos: ativos),
                  if (itens.isEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Nenhum foco de queimada num raio de $raio km nas '
                      'últimas 24 horas.',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Crédito exigido pela política de uso do OpenStreetMap.
class _CreditoMapa extends StatelessWidget {
  const _CreditoMapa();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomRight,
      child: ColoredBox(
        color: Color(0xCCFFFFFF),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            '© OpenStreetMap contributors',
            style: TextStyle(fontSize: 12, color: AppColors.preto),
          ),
        ),
      ),
    );
  }
}

/// O mapa de calor usa o gradiente obrigatório da paleta.
final _gradienteMapaDeCalor = {
  for (final (i, cor) in AppColors.mapaDeCalor.indexed)
    (i + 1) / AppColors.mapaDeCalor.length: MaterialColor(cor.toARGB32(), {
      500: cor,
    }),
};

class _MarcadorFoco extends StatelessWidget {
  const _MarcadorFoco({required this.item});

  final FocoPriorizado item;

  @override
  Widget build(BuildContext context) {
    final nivel = item.prioridade.nivel;
    return Semantics(
      button: true,
      label:
          'Foco em ${item.foco.local ?? 'município não informado'}, '
          'prioridade ${nivel.rotulo.toLowerCase()}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _mostrarDetalhes(context, item),
        child: Icon(
          Icons.local_fire_department,
          // A prioridade baixa usa cinza, que aparece sobre o mapa claro.
          color: nivel == NivelPrioridade.baixa
              ? AppColors.cinza
              : corDaPrioridade(nivel),
          size: 36,
          shadows: const [Shadow(color: AppColors.branco, blurRadius: 4)],
        ),
      ),
    );
  }
}

class _MarcadorFumaca extends StatelessWidget {
  const _MarcadorFumaca({required this.grupo, required this.distanciaKm});

  final GrupoRelatos grupo;
  final double distanciaKm;

  @override
  Widget build(BuildContext context) {
    final rotulo = '${rotuloRelatos(grupo.quantidade)} de fumaça';
    return Semantics(
      button: true,
      label: '$rotulo, sem foco do satélite',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          builder: (_) => SafeArea(
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              leading: const Icon(Icons.cloud_outlined, size: 32),
              title: Text(rotulo),
              subtitle: Text(
                '${Formatacao.distancia(distanciaKm)} · último '
                '${Formatacao.dia(grupo.ultimoEm).toLowerCase()}\n'
                'O INPE ainda não detectou fogo perto.',
              ),
              isThreeLine: true,
            ),
          ),
        ),
        child: const Icon(
          Icons.cloud,
          color: AppColors.cinza,
          size: 36,
          shadows: [Shadow(color: AppColors.branco, blurRadius: 4)],
        ),
      ),
    );
  }
}

void _mostrarDetalhes(BuildContext context, FocoPriorizado item) {
  final Foco foco = item.foco;
  showModalBottomSheet<void>(
    context: context,
    builder: (_) => SafeArea(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        title: Text(foco.local ?? 'Município não informado'),
        subtitle: Text(
          '${rotuloDistancia(item)} · '
          'risco ${foco.risco.rotulo.toLowerCase()}\n'
          'Detectado ${Formatacao.dia(foco.detectadoEm).toLowerCase()}'
          '${item.relatos > 0 ? '\n${rotuloRelatos(item.relatos)} de fumaça' : ''}',
        ),
        isThreeLine: true,
        trailing: SeloPrioridade(nivel: item.prioridade.nivel),
      ),
    ),
  );
}
