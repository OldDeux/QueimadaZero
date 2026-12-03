# Planejamento do desenvolvimento em sprints — QueimadaZero

## 1. Finalidade e fontes

O planejamento organiza as entregas das Unidades I e II em incrementos. O [escopo](escopo.md) define o produto e os critérios de aceitação, a [EAP](eap.md) agrupa o trabalho por entregável, e o backlog registra as tarefas e dependências no GitHub. As sprints abaixo agrupam evidências de execução para apoiar a avaliação e o planejamento do fechamento.

O planejamento original documentado no PR #32 contém issues, milestone, papéis por tarefa, quadro Kanban e fluxo de integração. Os registros consultados não confirmam calendário formal de sprints, duração fixa, cerimônias Scrum ou compromissos semanais por integrante. Por isso, as três janelas são **uma reconstrução retrospectiva**. O bloco de fechamento é **planejamento proposto**, sem data ou responsável novo. Datas citadas são observações de commits ou integrações no horário de Brasília, sem equivaler ao início ou ao término de uma sprint. [Planejamento original](https://github.com/OldDeux/QueimadaZero/pull/32) · [#33](https://github.com/OldDeux/QueimadaZero/issues/33) · [Project](https://github.com/users/marcos-grocha/projects/4)

**Referência de estado.** A base do planejamento é o histórico até `e68f075`, consultado em 02/12/2026. O resultado do merge local inclui os PRs #73, #74 e #75, posteriores à base `2075307`. [Comparação da base](https://github.com/OldDeux/QueimadaZero/compare/2075307...e68f075)

## 2. Backlog resumido

Os responsáveis são os atribuídos às issues na consulta. As prioridades **Essencial** e **Importante** vêm das funcionalidades F01–F09 do documento de requisitos. Elas indicam a prioridade da necessidade à qual a issue atende. Um traço indica que não foi localizada prioridade específica ou atribuição na consulta. O estado descreve a entrega observada e pode diferir do cartão ou da situação administrativa da issue. [Requisitos e priorização](requisitos.md#6-priorização-das-funcionalidades)

| Issue | Funcionalidade ou atividade | EAP | Prioridade | Dependências relevantes | Responsável na issue | Estado observado |
| --- | --- | --- | --- | --- | --- | --- |
| [#33](https://github.com/OldDeux/QueimadaZero/issues/33) | Organização do trabalho | 1.7.3 | — | Requisitos da Unidade II | marcos-grocha | Issues, milestone, quadro e fluxo registrados. |
| [#6](https://github.com/OldDeux/QueimadaZero/issues/6), [#7](https://github.com/OldDeux/QueimadaZero/issues/7), [#34](https://github.com/OldDeux/QueimadaZero/issues/34), [#36](https://github.com/OldDeux/QueimadaZero/issues/36) | Arquitetura, Riverpod, Docker e CI | 1.3.1, 1.6.1 | — | Base Flutter | marcos-grocha | Integrados nos PRs #37–#40. |
| [#15](https://github.com/OldDeux/QueimadaZero/issues/15), [#20](https://github.com/OldDeux/QueimadaZero/issues/20) | Navegação, tema e GPS | 1.2.1, 1.2.3, 1.4.1 | — | Base Flutter; GPS autorizado na #20 | marcos-grocha | Rotas, tema e controle de rastreamento integrados. |
| [#9](https://github.com/OldDeux/QueimadaZero/issues/9) | Entrada com nome local | 1.4.1 | — | Navegação e persistência local | VitoriaMaira | Perfil no dispositivo integrado no #64. |
| [#11](https://github.com/OldDeux/QueimadaZero/issues/11), [#16](https://github.com/OldDeux/QueimadaZero/issues/16) | Mapa, mapa de calor e focos INPE | 1.4.2, 1.5.1 | Essencial (F01, F02, F09) | API pública; #26 para relatos reais | #11: —; #16: marcos-grocha | Mapa e INPE integrados. A #11 segue aberta. |
| [#10](https://github.com/OldDeux/QueimadaZero/issues/10), [#17](https://github.com/OldDeux/QueimadaZero/issues/17) | AQI na Home, aba e atualização | 1.4.3, 1.5.1 | Importante (F06) | Open-Meteo e posição da #20, com alternativa sem GPS | #10: VitoriaMaira; #17: OldDeux, VitoriaMaira, Copilot | Home, aba, polling e AQI na prioridade integrados. A #17 e o PR #72 seguem abertos. |
| [#18](https://github.com/OldDeux/QueimadaZero/issues/18), [#19](https://github.com/OldDeux/QueimadaZero/issues/19) | Cache ambiental e mapa offline | 1.5.2, 1.5.3 | Importante (F08) | Aquisição de focos, vento, AQI e tiles | #18: —; #19: marcos-grocha | Cache de reserva e tiles vistos disponíveis. Cache ambiental completo e download de região com limitações. |
| [#12](https://github.com/OldDeux/QueimadaZero/issues/12), [#27](https://github.com/OldDeux/QueimadaZero/issues/27), [#28](https://github.com/OldDeux/QueimadaZero/issues/28), [#61](https://github.com/OldDeux/QueimadaZero/issues/61) | Formulário, câmera, GPS, foto tratada e hash | 1.4.5 | Essencial (F03) | Permissões; #20 para posição | #12: lauralimab; #27, #28 e #61: marcos-grocha | Fluxo local integrado. O PR #75 usa o hash na gravação remota. |
| [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [#26](https://github.com/OldDeux/QueimadaZero/issues/26), [#29](https://github.com/OldDeux/QueimadaZero/issues/29) | Base Firebase, envio anônimo e fila | 1.3.2, 1.5.4, 1.5.5 | Essencial para o registro colaborativo (F03) | #26 depende da #8. A fila depende do adaptador da #26 para sincronização real | #8: OldDeux; #26: —; #29: marcos-grocha | Base e fila integradas. Auth anônimo, lote e confirmação de reenvio integrados pelo PR #75 na `main`. Listagem por área pendente. |
| [#14](https://github.com/OldDeux/QueimadaZero/issues/14), [#24](https://github.com/OldDeux/QueimadaZero/issues/24) | Históricos e agrupamento | 1.4.6 | Importante para histórico próprio (F04) | #21 para alertas; #26 para dados reais de ocorrências | #14: lauralimab; #24: marcos-grocha | Agrupamento com fonte demonstrativa, fila consultável e histórico local de alertas na `main` pelo #73. A lista local de enviados foi integrada pelo #76. Detalhe e consulta remota permanecem pendentes. |
| [#21](https://github.com/OldDeux/QueimadaZero/issues/21), [#22](https://github.com/OldDeux/QueimadaZero/issues/22), [#25](https://github.com/OldDeux/QueimadaZero/issues/25) | Alertas locais, push regional e fumaça estimada | 1.4.4, 1.5.6 | Essencial (F05) | #20, focos e vento; push depende de #8, #68 e fonte de publicação | #21 e #25: marcos-grocha; #22: — | Alertas locais e estimativa integrados. Push regional pendente. |
| [#23](https://github.com/OldDeux/QueimadaZero/issues/23) | Classificação da prioridade | 1.4.2 | — | Focos, distância, AQI e dados de relatos quando disponíveis | marcos-grocha | Regra integrada no #55. AQI ligado na `main` pelo #74. O agrupamento ainda depende de uma consulta de ocorrências por área. |
| [#13](https://github.com/OldDeux/QueimadaZero/issues/13) | Orientações respiratórias | 1.4.7 | Importante (F07) | Navegação | lauralimab | Tela e conteúdo local integrados. |
| [#30](https://github.com/OldDeux/QueimadaZero/issues/30), [#35](https://github.com/OldDeux/QueimadaZero/issues/35), [#70](https://github.com/OldDeux/QueimadaZero/issues/70) | Testes, builds e execução em aparelho básico | 1.6.1–1.6.3 | — | Ambiente Docker, CI e versão candidata à entrega | #30: marcos-grocha; #35: lauralimab; #70: — | Testes e procedimentos de build versionados. Validação final em aparelho básico pendente. |
| [#68](https://github.com/OldDeux/QueimadaZero/issues/68), [#69](https://github.com/OldDeux/QueimadaZero/issues/69) | Identificador do aplicativo e segurança do Firebase | 1.3.3 | — | Configuração Android e base Firebase | — | Issues abertas. |
| [#31](https://github.com/OldDeux/QueimadaZero/issues/31), [#67](https://github.com/OldDeux/QueimadaZero/issues/67) | Documentação da Unidade II e revisão final | 1.7.1–1.7.5 | — | Código e evidências das integrações | #31: lauralimab; #67: — | Primeira atualização integrada. Consolidação acadêmica em andamento. |

## 3. Sprints reconstruídas a partir do histórico

### Sprint 1 — Fundação e organização

- **Registros observados:** 13 e 19/11/2026. Antes desse recorte, a Unidade I já havia produzido pesquisa, personas, requisitos, protótipos e apresentação. [Apresentação da Unidade I](apresentacaoFinalUnidadeI.pdf)
- **Objetivo e EAP:** tornar o app desenvolvível em equipe e rastrear atividades. Pacotes 1.3.1, 1.6.1 e 1.7.3.
- **Planejamento registrado:** estruturar o projeto Flutter, configurar execução local e CI, escolher a gerência de estado e organizar as issues. Responsável das issues #6, #7, #33, #34 e #36: Marcos.
- **Entregas verificadas:** Project, milestone, convenções de PR e issues no #32. Docker e Clean Architecture nos PRs #37 e #38 em 13/11. CI e Riverpod nos PRs #39 e #40 em 19/11.
- **Dependência e estado:** a base Flutter antecedeu a implementação por feature. O incremento de infraestrutura foi integrado. O quadro original ainda precisava ser acompanhado durante as entregas, e a documentação das sprints não constava como calendário formal.
- **Evidências:** [#32](https://github.com/OldDeux/QueimadaZero/pull/32), [#37](https://github.com/OldDeux/QueimadaZero/pull/37), [#38](https://github.com/OldDeux/QueimadaZero/pull/38), [#39](https://github.com/OldDeux/QueimadaZero/pull/39), [#40](https://github.com/OldDeux/QueimadaZero/pull/40).

### Sprint 2 — Fluxos de interface, GPS e primeira integração ambiental

- **Registros observados:** abertura do PR #41 em 23/11 e entregas integradas entre 24 e 27/11/2026.
- **Objetivo e EAP:** oferecer os primeiros fluxos navegáveis e preparar as entradas de dados para as features. Pacotes 1.2.1, 1.2.3, 1.4.1, 1.4.5–1.4.7, 1.5.1, 1.6.3 e 1.7.4.
- **Planejamento registrado:** #15 para navegação, #12–#14 para relato, dicas e histórico, #20 para GPS, #17 para dados ambientais e #35 para builds. Laura conduziu os PRs das primeiras telas, builds e atualização dos docs. Marcos conduziu navegação e GPS. Victor abriu o PR #41 da primeira integração com Open-Meteo.
- **Entregas verificadas:** navegação e tema, dicas, interfaces de alertas e Meus relatos, formulários iniciais, GPS com opção de desativar, primeira integração ambiental e procedimento de build Android e Web. O commit `935619a` de Maíra Ribeiro, datado de 25/11, já modelava as faixas de AQI. A entrega do card entrou na `main` posteriormente.
- **Dependências e estado:** as telas dependeram da infraestrutura anterior. O incremento visual foi integrado com partes do monitoramento e da localização. Foto e confirmação de GPS, dados reais no histórico e envio remoto ainda precisavam de integração.
- **Evidências:** [#41](https://github.com/OldDeux/QueimadaZero/pull/41), [#42](https://github.com/OldDeux/QueimadaZero/pull/42), [#43](https://github.com/OldDeux/QueimadaZero/pull/43), [#44](https://github.com/OldDeux/QueimadaZero/pull/44), [#45](https://github.com/OldDeux/QueimadaZero/pull/45), [#46](https://github.com/OldDeux/QueimadaZero/pull/46), [#47](https://github.com/OldDeux/QueimadaZero/pull/47), [#48](https://github.com/OldDeux/QueimadaZero/pull/48).

### Sprint 3 — Monitoramento, denúncia local e integração da base Firebase

- **Registros observados:** integrações de 30/11 a 02/12/2026, incluindo as entregas noturnas de 02/12 no horário de Brasília. Os horários UTC de alguns desses PRs já aparecem como 03/12 no GitHub.
- **Objetivo e EAP:** ligar o mapa às fontes reais, completar a captura local, criar mecanismos offline e habilitar a próxima etapa de comunicação com o Firebase. Pacotes 1.3.2, 1.4.1–1.4.6, 1.5.1–1.5.5 e 1.6.1–1.6.2.
- **Planejamento registrado:** mapa e INPE (#11 e #16), registro e foto (#12, #27, #28 e #61), fila (#29), Firebase (#8 e #26), cache offline (#19), prevenção (#21 e #23–#25), entrada e AQI (#9, #10 e #17), testes (#30) e evolução do histórico (#14).
- **Entregas verificadas:** Thaíssa apresentou o mapa no #54. Marcos integrou INPE, alerta local, foto tratada, deduplicação, prioridade, agrupamento, fila, mapa offline, fumaça pelo vento e testes. Laura integrou câmera e confirmação de GPS. Maíra apresentou o card de AQI e a entrada com nome. Victor integrou a base Firebase no #59, com aprovação de Marcos. [PRs #50–#58](https://github.com/OldDeux/QueimadaZero/pulls?q=is%3Apr+is%3Amerged+merged%3A2026-11-30..2026-12-02) · [#59](https://github.com/OldDeux/QueimadaZero/pull/59) · [#62](https://github.com/OldDeux/QueimadaZero/pull/62) · [#63](https://github.com/OldDeux/QueimadaZero/pull/63) · [#64](https://github.com/OldDeux/QueimadaZero/pull/64) · [#65](https://github.com/OldDeux/QueimadaZero/pull/65) · [#66](https://github.com/OldDeux/QueimadaZero/pull/66) · [#71](https://github.com/OldDeux/QueimadaZero/pull/71)
- **Últimas integrações verificadas na main:** Laura integrou o histórico local de alertas no #73. Maíra publicou o #74, que integra aba de qualidade do ar, polling de cinco minutos e ligação do AQI à prioridade. O PR #72 continua aberto. A confirmação de fechamento da #17 deve considerar a sobreposição desses PRs. O [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75), publicado por Maíra, ligou o envio da fila ao Auth anônimo e ao Firestore. [#72](https://github.com/OldDeux/QueimadaZero/pull/72) · [#73](https://github.com/OldDeux/QueimadaZero/pull/73) · [#74](https://github.com/OldDeux/QueimadaZero/pull/74)
- **Dependências e estado:** a geração de alertas usa posição e focos. A estimativa usa vento e dados salvos. O fluxo local de relato já persiste foto tratada, posição e horário. O Auth e a escrita real estão na `main` pelo PR #75. A fila pode enviar e confirmar o relato. O [PR #76](https://github.com/OldDeux/QueimadaZero/pull/76) integra a lista de enviados do dispositivo. A leitura colaborativa por área ainda falta. O FCM regional ainda depende da #22.

### Fechamento — planejamento proposto

Os registros consultados não atribuem as issues #22, #26, #67, #68, #69 e #70 a integrantes. A ordem abaixo parte das dependências, sujeita à confirmação do grupo.

| Ordem de verificação | Pacotes EAP | Resultado esperado |
| --- | --- | --- |
| 1. Consolidar a versão de referência | 1.4.3, 1.4.6, 1.5.1 e 1.7.4 | Conferir a versão candidata com os PRs #73, #74 e #75 e o que falta na #17 e na #14. |
| 2. Fechar os fluxos de rede | 1.3.3, 1.5.2, 1.5.4–1.5.6 | Comprovar o reenvio da fila com a escrita já integrada, ligar a leitura por área e decidir identificador e serviço de publicação do FCM. Validar os limites do cache ambiental complementar. |
| 3. Validar e documentar o produto | 1.6.1–1.6.3 e 1.7.1–1.7.5 | Executar análise e testes, verificar o build em aparelho básico e consolidar os artefatos técnicos. Entregar a versão executável e a documentação para a apresentação e submissão no Teams. |

## 4. Evolução das entregas

O diagrama mostra marcos observados e a sequência proposta para fechamento. Há trabalho em paralelo, como os primeiros commits de AQI enquanto as telas iniciais ainda entravam na `main`.

```mermaid
flowchart TD
    U["Unidade I: descoberta e protótipos"] --> S1["Sprint 1: base, Docker, CI e quadro"]
    S1 --> S2["Sprint 2: navegação, telas, GPS e ambiente"]
    S2 --> S3["Sprint 3: mapa, relato local, offline e base Firebase"]
    S3 --> M["Main remota: histórico de alertas, AQI e envio ao Firestore"]
    S3 --> F["Fechamento proposto: consulta de relatos e FCM"]
    M --> V["Validação da versão integrada"]
    F --> V
    V --> E["Documentação, demonstração e submissão"]
```

## 5. Acompanhamento e gestão

- **Issues e Project:** o planejamento agrupou o trabalho no milestone **Unidade II** e usou labels por área e as colunas **Backlog geral**, **Em desenvolvimento**, **Em review** e **Concluído**. O histórico do projeto registra automações para mover cartões conforme PRs e issues. A consulta ao Project confirmou sua disponibilidade, sem comprovar datas formais de iterações ou o histórico de movimentação de cada cartão. [#33](https://github.com/OldDeux/QueimadaZero/issues/33) · [Project](https://github.com/users/marcos-grocha/projects/4)
- **Branches, commits e PRs:** o grupo separou mudanças por feature, como `feat/firebase-config` e `feat/historico-alertas-14`. Os PRs registram implementação, vínculos e revisões. O template prevê `Closes #N` para fechar a issue quando o PR entrega todo o trabalho. Um exemplo de revisão registrada é a aprovação de Marcos no PR #59. [Template de PR](../.github/pull_request_template.md) · [Revisão do PR #59](https://github.com/OldDeux/QueimadaZero/pull/59#pullrequestreview-6150660204)
- **Integração e qualidade:** o histórico da `main` registra merges, correções e mudanças de base. O CI executa análise e testes, e o #62 mapeia os cenários automatizados. O README registra contribuições e instruções de execução, e o CHANGELOG explica as entregas e limites de cada versão. [CI](../.github/workflows/ci.yml) · [Testes](testes-automatizados.md) · [README](../README.md) · [CHANGELOG](../CHANGELOG.md)

## 6. Contribuições individuais verificadas

A coluna de atribuição identifica responsabilidade registrada. A coluna de evidência registra entregas, autoria ou revisão verificáveis. Autoria do PR, aprovação e integração correspondem a ações distintas.

| Integrante | Atribuição registrada | Entregas e evidências |
| --- | --- | --- |
| Laura de Jesus Lima Brito (`lauralimab`) | Personas e requisitos não funcionais no README e, na Unidade II, #12, #13, #14, #31 e #35. | PRs de orientações (#43), interfaces e histórico de alertas (#44 e #73), documentação (#45), formulários, câmera e confirmação de posição (#46, #56 e #71), e build no Docker (#47). O commit `8356546` registra a confirmação de GPS. |
| Marcos Araújo Goulart (`marcos-grocha`) | Pesquisa e CRUD no README e atribuições em #6, #7, #15, #16, #19–#21, #23–#25, #27–#30, #33, #34, #36 e #61. | PRs do planejamento e infraestrutura (#32, #37–#40), navegação e localização (#42, #48), foco e proximidade (#50, #51), foto e duplicidade (#52, #53 e #60), prioridade, agrupamento e fila (#55, #57 e #58), testes, mapa offline e vento (#62, #65 e #66). Também aprovou o PR #59. |
| Victor Felipe Santos Melo (`OldDeux`) | Organização inicial, requisitos e protótipo de alta fidelidade no README. Atribuído às issues #8 e #17 na consulta. | Autor dos PRs da primeira integração ambiental (#41), permissões Android e integração de branches (#49) e Firebase (#59). Registros da modelagem e dos diagramas de classes constam no README e nos commits `5687eac` e `e1ec808`. |
| Vitória Maíra Evangelista Ribeiro (`VitoriaMaira`) | README, requisitos funcionais e fluxos no README. Atribuída a #9, #10 e #17. | PRs do card de AQI (#63), entrada local (#64), atualização periódica e prioridade (#74) e publicação do PR de envio (#75), além do PR #72 ainda aberto na consulta. O commit `935619a` registra o domínio inicial de qualidade do ar. |
| Thaíssa da Silva Araujo (`thaixzy`) | Slides e protótipo de baixa fidelidade no README. A issue #11 estava sem responsável na consulta. | Autora do PR #54 de mapa de focos e mapa de calor. O commit `919b1b9` registra o protótipo de baixa fidelidade na Unidade I. |

Os PRs desta tabela podem ser consultados no [histórico de pull requests](https://github.com/OldDeux/QueimadaZero/pulls?q=is%3Apr). A divisão acadêmica registrada no [README](../README.md#responsabilidades) também cobre atribuições que antecedem a implementação do app.

## 7. Riscos, dependências e problemas observados

| Tipo | Evidência ou condição | Efeito no fechamento |
| --- | --- | --- |
| Risco de indisponibilidade | INPE e Open-Meteo dependem de rede. Timeout e resposta inválida são contemplados no código e na suíte. | Verificar cache, data da medição e estado de erro em rede ruim. O cache de tiles só cobre áreas já vistas. [Mapa offline](mapa-offline.md) |
| Dependência de Firebase | A #8 fornece a base e o PR #75 abre sessão e envia o lote na `main`. | O envio pode ser validado na versão atual da `main`. O agrupamento ainda precisa da leitura por área, e o detalhe e a consulta remota de enviados seguem pendentes. [Modelagem](modelagem-firestore.md) |
| Dependência do push | A #22 precisa do identificador da #68, de permissões e de um serviço autorizado que publique as mensagens. | A presença do SDK no APK não comprova entrega regional. [#22](https://github.com/OldDeux/QueimadaZero/issues/22) |
| Problema observado na integração | A integração do PR #59 exigiu atualização com a `main` e resolução de conflitos. | O commit `407b1f0` registra a integração com a base mais recente antes do merge. Mudanças posteriores também devem ser verificadas no código e nos documentos. |
| Problema observado na preparação de fotos | O limite de 500 KiB podia ser excedido após a última redução de qualidade. | O PR #60 corrigiu o caso. Convém repetir a validação com a versão que será apresentada. [#60](https://github.com/OldDeux/QueimadaZero/pull/60) |
| Risco de permissão e uso em campo | GPS, câmera e notificações dependem de permissão e das capacidades do dispositivo. | Validar recusa da permissão, confirmação de posição e legibilidade. O teste em aparelho básico segue na #70. |
| Risco de integração e prazo acadêmico | O enunciado marca apresentações em 03/12 e 10/12/2026 e exige app executável e entrega do link no Teams. | Confirmar a data da equipe, fechar as dependências da demonstração e registrar sua execução. A submissão não foi verificada pelo histórico Git. |

## 8. Situação na data da consulta

- **Implementados na referência analisada:** perfil com nome, GPS, focos INPE e mapa de calor, dicas, alertas locais, foto com compressão e hash, fila persistente, estimativa pelo vento, card e aba de AQI com atualização periódica, histórico local de alertas e base Firebase com envio de relatos.
- **Parciais:** mapa offline restrito aos trechos vistos, cache ambiental de reserva e agrupamento com fonte de demonstração. O histórico local de enviados foi integrado pelo PR #76; detalhe e consulta remota não fazem parte dessa entrega.
- **Pendentes ou em desenvolvimento:** consulta de ocorrências para o agrupamento, FCM regional (#22), cache completo (#18), revisão final (#67) e validação em aparelho básico (#70).
- **Entregáveis acadêmicos:** requisitos, personas, pesquisa, protótipos, navegação, diagramas de classes e [casos de uso](diagrama-de-casos-de-uso.md), modelagem, escopo, EAP e este planejamento estão disponíveis. O registro de IA continua pendente. A apresentação e a submissão finais não foram verificadas.

O [escopo](escopo.md), a [EAP](eap.md) e a [modelagem do Firestore](modelagem-firestore.md) registram o estado remoto em `e68f075`. O código dos PRs #73–#75 está no resultado do merge local. Para validar a entrega, use uma versão que inclua esses PRs e registre os resultados.

## 9. Rastreabilidade dos incrementos

| Incremento | Escopo e requisitos | EAP | Registro de execução ou critério de entrega |
| --- | --- | --- | --- |
| Fundação | Escopo técnico e requisitos de manutenibilidade e testabilidade. | 1.3.1, 1.6.1, 1.7.3 | Planejamento #33, PRs #32 e #37–#40 e [arquitetura](arquitetura.md). |
| Fluxos e GPS | RF05–RF12, RNF01–RNF04 e RNF10. | 1.2, 1.4.1, 1.4.5–1.4.7 | PRs #41–#48, [protótipo de alta fidelidade](prototipoAltaFidelidade.pdf) e [navegação](navegacao.md). |
| Monitoramento, relato e offline | RF01–RF11, RF13–RF15, RNF07–RNF09 e aditivo de AQI, alertas e vento. | 1.3.2, 1.4, 1.5 e 1.6 | PRs #50–#66, #71, #73 e #74; [fila](fila-relatos.md), [mapa offline](mapa-offline.md) e [Firebase](modelagem-firestore.md). |
| Fechamento proposto | Critérios de execução, testes, sincronização, push e documentação da avaliação. | 1.5.4–1.5.6, 1.6 e 1.7 | Evidência de integração e execução conforme os [critérios de aceitação](escopo.md#10-critérios-de-aceitação) e o estado das issues #22, #26, #67 e #70. |
