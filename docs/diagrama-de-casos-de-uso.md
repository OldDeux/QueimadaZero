# Diagrama de Casos de Uso — QueimadaZero

O diagrama representa as ações disponíveis no código integrado da Unidade II e os fluxos ainda previstos no estudo de caso. As regras de registro, privacidade e alertas estão atualizadas com a confirmação de GPS, a fila offline e o envio anônimo ao Firestore. [Escopo](escopo.md) · [Requisitos](requisitos.md) · [Navegação](navegacao.md)

## Atores

| Ator | Papel |
| --- | --- |
| Pessoa usuária | Consulta focos, alertas, qualidade do ar e orientações. Pode registrar fumaça e acompanhar a fila. Inclui moradores e brigadistas, sem perfis de acesso separados no app. [Personas](personas.md) |
| Dispositivo | Fornece GPS, câmera e galeria mediante as permissões da plataforma. |
| INPE e OpenStreetMap | Fornecem os focos públicos e os tiles do mapa, respectivamente. |
| Open-Meteo | Fornece as medições de qualidade do ar e vento usadas pelo aplicativo. |
| Firebase Auth e Firestore | Fornecem a sessão anônima e o armazenamento remoto dos relatos. |

## Casos de uso implementados

Os atores estão fora do limite do aplicativo. As linhas ligam atores aos casos de uso em que participam. As setas pontilhadas rotuladas `«include»` indicam ações obrigatórias para completar o caso principal.

```mermaid
flowchart LR
    Pessoa["Pessoa usuária"]
    Dispositivo["Dispositivo: GPS, câmera e galeria"]
    INPE["INPE"]
    OSM["OpenStreetMap"]
    Meteo["Open-Meteo"]
    Firebase["Firebase Auth e Firestore"]

    subgraph App["QueimadaZero"]
        direction TB
        UC01(["UC01 · Identificar-se no aparelho e sair"])
        UC02(["UC02 · Consultar focos, mapa e detalhes"])
        UC03(["UC03 · Consultar qualidade do ar"])
        UC04(["UC04 · Controlar o rastreamento"])
        UC05(["UC05 · Receber e consultar alertas locais"])
        UC06(["UC06 · Registrar relato de fumaça"])
        UC07(["UC07 · Capturar ou selecionar foto"])
        UC08(["UC08 · Confirmar localização"])
        UC09(["UC09 · Consultar fila e histórico local"])
        UC10(["UC10 · Sincronizar relato com o Firestore"])
        UC11(["UC11 · Consultar orientações respiratórias"])

        UC06 -.->|«include»| UC07
        UC06 -.->|«include»| UC08
        UC09 -.->|Aciona o envio manual com conexão| UC10
    end

    Pessoa --- UC01 & UC02 & UC03 & UC04 & UC05 & UC06 & UC09 & UC11
    INPE --- UC02
    OSM --- UC02
    Meteo --- UC03 & UC05
    Dispositivo --- UC04 & UC07 & UC08
    Firebase --- UC10
```

## Regras e rastreabilidade

| Caso | Comportamento e condições | Referência |
| --- | --- | --- |
| UC01 · Perfil local | Valida e guarda o nome no dispositivo. Sair remove o nome e volta à entrada. | [Navegação](navegacao.md) · [PR #64](https://github.com/OldDeux/QueimadaZero/pull/64) |
| UC02 · Focos | Consulta mapa, lista, camada de calor e painel do marcador. Exibe dados públicos e pode reutilizar focos salvos e tiles já vistos sem conexão. | RF01–RF04, RF13–RF15 · [Focos](focos.md) · [Mapa offline](mapa-offline.md) |
| UC03 · Qualidade do ar | Consulta o AQI, a faixa e o horário na Home e na aba dedicada. A medição usa o GPS quando disponível ou Aracaju como alternativa. Atualiza a cada cinco minutos e pode recorrer ao cache próximo quando a API falha. | RF11 · [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) |
| UC04 · Rastreamento | Explica o uso do GPS, solicita permissão e permite desligar o rastreamento. | RF05, RNF04 · [Localização](localizacao.md) |
| UC05 · Alertas locais | Quando o monitor gera um alerta, a pessoa pode abrir seu detalhe, consultar o histórico e ajustar som e vibração nas configurações. O app evita alertas repetidos pelo ID do foco. Com focos salvos e vento válido, a distância pode ser calculada até a fumaça estimada. | RF10 · [Alertas](alertas.md) · [Fumaça pelo vento](fumaca-vento.md) · [PR #73](https://github.com/OldDeux/QueimadaZero/pull/73) |
| UC06 · Registrar fumaça | Requer foto preparada e posição confirmada. A descrição é opcional. Salva na fila, inclusive offline, e abre Meus relatos. Se o hash já estiver na fila ou no registro local de envios, exibe um aviso. | RF06, RNF07–RNF09 · [Fila](fila-relatos.md) · [Navegação](navegacao.md) |
| UC07 · Foto | Abre a câmera ou a galeria. O processamento remove EXIF e comprime o JPEG até 500 KiB. Cancelar devolve a pessoa ao formulário. | RF08 · [Foto do relato](foto-relato.md) |
| UC08 · GPS confirmado | A pessoa confirma as coordenadas exibidas. Se o GPS for desligado, falhar ou for solicitada uma atualização, a confirmação precisa ser refeita. A posição é a de quem observou a fumaça. | RF07, RNF04 · [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71) |
| UC09 · Fila | Meus relatos exibe pendências e envios registrados no dispositivo e permite tentativa manual com conexão. | RF09, RNF09 · [Fila](fila-relatos.md) |
| UC10 · Sincronização | Com rede, a fila pode tentar enviar automaticamente ou a pedido da pessoa. O app usa uma sessão anônima e grava os dois documentos juntos pelo mesmo hash, sem nome ou UID. A confirmação retira o item da fila; falhas mantêm o item para nova tentativa. | RNF04, RNF09 · [Envio anônimo](envio-anonimo.md) · [Modelagem do Firestore](modelagem-firestore.md) · [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75) |
| UC11 · Orientações | Consulta dicas de proteção respiratória armazenadas no app, inclusive sem internet. | RF12 · [Navegação](navegacao.md) |

## Casos previstos e limites atuais

| Caso previsto | Situação |
| --- | --- |
| Consultar detalhe de relato enviado | Meus relatos já lista envios locais com identificador e horário desde o PR #76. O detalhe completo e o histórico remoto por perfil ainda não existem. [#14](https://github.com/OldDeux/QueimadaZero/issues/14) |
| Exibir relatos reais agrupados no mapa | O app grava `ocorrencias` e pode verificar um reenvio por ID. A consulta por área que alimentaria o agrupamento ainda não está ligada. O algoritmo pode ser demonstrado com dados de exemplo. [Agrupamento](agrupamento-relatos.md) |
| Receber alerta regional com o app fechado | O alerta local está implementado. O fluxo de push regional via FCM está pendente. [#22](https://github.com/OldDeux/QueimadaZero/issues/22) |
| Baixar uma região para uso offline | O mapa reutiliza trechos já vistos. A política do provedor atual limita a pré-busca de regiões. [Mapa offline](mapa-offline.md) |
| Registrar sem foto | O requisito prevê adicionar a imagem quando disponível, e o Firestore aceita a ausência do campo. O formulário atual exige foto para enfileirar. [RF08](requisitos.md#rf08--adicionar-imagem-à-ocorrência) · [Modelagem do Firestore](modelagem-firestore.md) |
