# Alerta de proximidade

O alerta de proximidade avisa quando surge um foco de queimada perto da pessoa. É a funcionalidade mais importante do app (F05 em [`requisitos.md`](requisitos.md)). O código fica em `app/lib/features/alertas/`.

## Regras

* **Raio de 10 km.** A fumaça de um foco a essa distância já pode chegar até a pessoa, dependendo do vento. O valor fica em `VerificarProximidade.raioPadraoKm`.
* **Sem dados novos do INPE,** a distância é até a fumaça estimada pelo vento ([`fumaca-vento.md`](fumaca-vento.md)).
* **Em tempo real.** A distância é recalculada a cada nova posição do GPS e a cada nova lista de focos.
* **Sem repetição.** Cada foco gera um alerta só uma vez. O histórico fica salvo no celular, então o aviso não se repete nem depois de fechar e abrir o app.
* **Vários focos de uma vez.** A tela abre o alerta do foco mais importante ([`prioridade-focos.md`](prioridade-focos.md)), e os outros aparecem em "Alertas anteriores".
* **Respeita a localização.** Com a localização desligada ([`localizacao.md`](localizacao.md)), nada é verificado.
* **Som e vibração.** O alerta toca e vibra. As duas opções começam ligadas e podem ser desligadas nas configurações.

A distância é a linha reta entre os dois pontos, calculada com a fórmula de haversine, que considera a curvatura da Terra.

## Como funciona

1. O `MonitorProximidade` acompanha o `posicaoProvider` (localização) e o `focosAtivosProvider` (focos do INPE, ver [`focos.md`](focos.md)).
2. A cada mudança, o caso de uso `VerificarProximidade` calcula as distâncias, descarta os focos que já geraram alerta e salva os novos.
3. O `OuvinteAlertas`, que fica em volta de todo o app, toca o som, vibra e abre a tela do alerta.

## Para as outras issues

* **#14 (tela de alertas):** `AlertasPage` consulta o `alertasProvider`, mostra o histórico local do mais novo para o mais antigo e abre o detalhe selecionado. [PR #73](https://github.com/OldDeux/QueimadaZero/pull/73)
* **#22 (notificação com o app fechado):** fluxo de push regional ainda pendente. O monitor atual e o histórico local não dependem do envio por FCM.

## Demonstração

Os focos vêm do INPE, então o alerta só aparece se houver um foco real perto. Para ver o alerta funcionando em qualquer lugar, gere o app com os focos de exemplo:

```bash
docker compose run --rm flutter build web --dart-define=FOCOS_DEMONSTRACAO=true
```

Os 3 focos de exemplo ficam a 3,2 km, 7,5 km e 25 km do centro de Salvador.
