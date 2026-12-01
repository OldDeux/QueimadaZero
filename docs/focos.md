# Focos do INPE

Os focos de queimada vêm do Programa Queimadas do INPE. O código fica em `app/lib/features/focos/`.

## De onde vêm os dados

O app consulta o GeoServer do INPE (TerraBrasilis), na camada `dados_abertos:focos_48h_br_todosats`:

* **Todos os satélites, últimas 48 horas.** O satélite de referência passa só duas vezes por dia. Com todos os satélites, um foco novo aparece em minutos.
* **Só a região da pessoa.** A consulta pede um retângulo em volta da posição, e não o Brasil inteiro. Num dia de muita queimada, o Brasil inteiro passa de 20 mil focos.
* **Resposta em GeoJSON**, com um `id` fixo para cada detecção, o município, o estado e o risco de fogo.

A URL é montada em `FocosInpeDataSource.consulta`. Para ver a resposta no navegador:

```
https://terrabrasilis.dpi.inpe.br/queimadas/geoserver/wfs?service=WFS&version=2.0.0&request=GetFeature&typeNames=dados_abertos:focos_48h_br_todosats&outputFormat=application/json&bbox=-13.22,-38.78,-12.68,-38.22,urn:ogc:def:crs:EPSG::4326
```

## Regras

* **Raio de 30 km em volta da pessoa.** É bem maior que o raio do alerta (10 km, ver [`alertas.md`](alertas.md)). A posição é arredondada em 0,05° (cerca de 5,5 km), então andar alguns metros não gera uma nova consulta.
* **Ativo é o foco das últimas 24 horas.** Os focos de 24 a 48 horas atrás ficam de fora.
* **Detecções do mesmo fogo viram um foco só.** O GOES detecta o mesmo fogo a cada 10 minutos, e cada detecção vem com um `id` diferente. As detecções a até 2 km umas das outras são juntadas. O foco fica com o `id` e a posição da primeira detecção, a hora da mais recente, o maior risco e a ocupação mais habitada. Num teste no Pará, 720 detecções em 24 horas viraram 47 focos. Sem isso, o alerta avisaria de novo a cada passagem do satélite.
* **Atualização a cada 10 minutos**, que é o intervalo em que o INPE publica focos novos.
* **Sem localização, sem consulta.** Com a localização desligada ([`localizacao.md`](localizacao.md)), a tela pede para ativar e nada é buscado.

### Risco

O INPE informa o risco de fogo de 0 a 1. O app usa as faixas do próprio INPE:

| Risco do INPE | No app |
| --- | --- |
| Até 0,40 (mínimo e baixo) | Baixo |
| Até 0,70 (médio) | Moderado |
| Até 0,95 (alto) | Alto |
| Acima de 0,95 (crítico) | Crítico |
| -999 (não calculado) | Indefinido |

## Falhas

| Situação | O que acontece |
| --- | --- |
| Sem internet ou o INPE não responde em 15 segundos | `NetworkFailure` |
| O INPE responde com erro (ex.: 500) | `ServerFailure` |
| Resposta que não é o GeoJSON esperado | `ServerFailure` |

Antes de mostrar o erro, o repositório tenta a **última busca salva**. Ela é usada se a posição atual estiver a até 15 km do centro da busca salva. Nesse caso, a tela mostra os focos com o aviso "Não foi possível atualizar. Mostrando os focos salvos", com a hora em que foram obtidos.

Sem busca salva, a tela mostra o estado de erro do `AsyncValueView` ("Você está offline" ou "Algo deu errado") com o botão "Tentar novamente".

Só a última área consultada fica salva. O cache completo, com leitura offline first, é da issue #18.

## Na tela

Enquanto o mapa (#11) não fica pronto, a tela inicial mostra a lista "Focos perto de você": município, distância, risco, hora da detecção e prioridade, do mais importante ao menos importante ([`prioridade-focos.md`](prioridade-focos.md)). Embaixo do título ficam a fonte e a hora da atualização.

## Para as outras issues

* **#11 (mapa):** use o `focosAtivosProvider`. Ele já traz os focos agrupados, e o widget `SituacaoFocos` mostra a fonte, a hora e o aviso de dados salvos.
* **#18 (cache):** troque o `SharedPreferencesFocosDataSource` pelo banco local, mantendo o contrato `FocosLocalDataSource`.
* **Para testar sem um foco real perto**, use o modo de demonstração descrito em [`alertas.md`](alertas.md).
