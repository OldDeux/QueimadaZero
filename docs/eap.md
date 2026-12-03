# Estrutura Analítica do Projeto — QueimadaZero

## 1. QueimadaZero

A EAP reúne o trabalho previsto para o aplicativo e para a entrega acadêmica. Ela parte do [escopo do projeto](escopo.md) e cobre a descoberta e os protótipos da Unidade I, além da implementação, das integrações, da validação e dos artefatos da Unidade II. Cada entrega tem um pacote principal. Por exemplo, a definição dos requisitos fica em descoberta, enquanto a consolidação das evidências no repositório fica em documentação.

O estado dos pacotes considera o código em `e68f075`, incluído no resultado do merge local, e os registros do GitHub consultados em 02/12/2026. **Concluído** indica que o entregável descrito foi encontrado. **Em desenvolvimento** indica entrega parcial ou mudança em revisão. **Pendente** indica trabalho previsto sem entrega verificada para aquele pacote. **Não verificado** indica que a evidência disponível não permite confirmar o estado. A validação do aplicativo completo tem pacote próprio. Uma issue fechada, por si só, não confirma a aceitação do produto.

## Visão hierárquica

O diagrama apresenta as sete áreas de entrega e um exemplo de pacote por área. O dicionário abaixo contém a decomposição completa.

```mermaid
flowchart TD
    Q["1. QueimadaZero"]
    Q --> P["1.1 Planejamento e descoberta"]
    Q --> D["1.2 Design e experiência"]
    Q --> A["1.3 Arquitetura e infraestrutura"]
    Q --> F["1.4 Funcionalidades"]
    Q --> I["1.5 Integrações e offline"]
    Q --> V["1.6 Testes e validação"]
    Q --> E["1.7 Documentação e entrega"]
    P --> P2["1.1.2 Requisitos, personas e escopo"]
    D --> D2["1.2.2 Protótipos de baixa e alta fidelidade"]
    A --> A2["1.3.2 Base Firebase"]
    F --> F5["1.4.5 Formulário e foto do relato"]
    I --> I4["1.5.4 Fila offline e sincronização"]
    V --> V3["1.6.3 Build e execução da versão final"]
    E --> E2["1.7.2 Modelagem do Firestore"]
```

## Dicionário simplificado

### 1.1 Planejamento e descoberta

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.1.1 | Pesquisa e benchmark | Caracterizar o problema das queimadas, a exposição à fumaça e as soluções semelhantes. | [Estudo de caso](estudo-de-caso.md), [pesquisa](pesquisa.md) e [benchmark](benchmark.md). | — | **Concluído.** Artefatos da Unidade I disponíveis. |
| 1.1.2 | Requisitos, personas e escopo | Delimitar o produto a partir das necessidades de Ana Maria e Joaquim Ferreira, das regras do estudo de caso e da avaliação. | [Requisitos](requisitos.md), [personas](personas.md) e [escopo](escopo.md). | [#31](https://github.com/OldDeux/QueimadaZero/issues/31), [#67](https://github.com/OldDeux/QueimadaZero/issues/67) | **Concluído.** Os artefatos existem. A atualização final do estado das entregas está em 1.7.4. |

### 1.2 Design e experiência

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.2.1 | Identidade, usabilidade e acessibilidade | Definir contraste, legibilidade, áreas de toque e destaque para ações urgentes. | [Justificativas de design](justificativas.md) e tema da interface. | [#15](https://github.com/OldDeux/QueimadaZero/issues/15) | **Concluído.** Diretrizes e tema disponíveis. A verificação no aparelho final está em 1.6.3. |
| 1.2.2 | Protótipos de baixa e alta fidelidade | Representar visualmente os fluxos principais da Unidade I. | [Protótipo de baixa fidelidade](prototipoBaixaFidelidade.pdf) e [protótipo de alta fidelidade](prototipoAltaFidelidade.pdf). | — | **Concluído.** Ambos estão versionados. |
| 1.2.3 | Navegação | Representar a entrada, as abas, as rotas e os atalhos entre telas. | Rotas do app e [fluxo de navegação](navegacao.md). | [#15](https://github.com/OldDeux/QueimadaZero/issues/15) | **Concluído.** Fluxo implementado e registrado. A comparação com a versão final integra 1.6.3. |

### 1.3 Arquitetura e infraestrutura

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.3.1 | Base Flutter, arquitetura e ambiente | Estruturar Flutter e Dart por feature, com Clean Architecture, Riverpod e contratos para persistência local. Manter ambiente Docker, Git e CI. | Código-base, configuração de execução e [arquitetura](arquitetura.md). | [#6](https://github.com/OldDeux/QueimadaZero/issues/6), [#7](https://github.com/OldDeux/QueimadaZero/issues/7), [#34](https://github.com/OldDeux/QueimadaZero/issues/34), [#36](https://github.com/OldDeux/QueimadaZero/issues/36) | **Concluído.** Base, ambiente e pipeline disponíveis. Os usos específicos da persistência ficam em 1.5. |
| 1.3.2 | Base Firebase | Disponibilizar inicialização Android e Web, configuração do Google Services, regras, índices e emuladores. | Integração de infraestrutura e arquivos de configuração versionados. | [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59) | **Concluído.** O PR está na `main`. O uso pelo fluxo de relatos está em 1.5.5. |
| 1.3.3 | Identificador e segurança da integração | Definir o identificador definitivo do app e avaliar o reforço de App Check e as restrições das chaves de API. | Identificador e controles de segurança documentados e configurados conforme as decisões da equipe. | [#68](https://github.com/OldDeux/QueimadaZero/issues/68), [#69](https://github.com/OldDeux/QueimadaZero/issues/69) | **Pendente.** São frentes abertas. |

### 1.4 Funcionalidades

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.4.1 | Entrada e localização | Validar e guardar o nome local. Permitir ligar ou desligar o rastreamento e disponibilizar o GPS autorizado. | Entrada, saída, preferências de rastreamento e [localização](localizacao.md). | [#9](https://github.com/OldDeux/QueimadaZero/issues/9), [#20](https://github.com/OldDeux/QueimadaZero/issues/20) | **Concluído.** Perfil e GPS disponíveis no aparelho. A sessão anônima fica em 1.5.5. |
| 1.4.2 | Mapa, focos e prioridade | Apresentar focos do INPE em mapa, lista e mapa de calor. Classificar por fatores disponíveis, incluindo AQI e relatos quando integrados. | Consulta dos focos, detalhes e [prioridade](prioridade-focos.md). | [#11](https://github.com/OldDeux/QueimadaZero/issues/11), [#16](https://github.com/OldDeux/QueimadaZero/issues/16), [#23](https://github.com/OldDeux/QueimadaZero/issues/23) | **Em desenvolvimento.** Mapa e classificação disponíveis. AQI integrado na `main` pelo PR #74. Falta alimentar a classificação com relatos reais. |
| 1.4.3 | Qualidade do ar nas telas | Mostrar o card da Home, a aba dedicada, o horário e as faixas do AQI. | Consulta ambiental para a pessoa e orientação conforme a faixa. | [#10](https://github.com/OldDeux/QueimadaZero/issues/10), [#17](https://github.com/OldDeux/QueimadaZero/issues/17), [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) | **Concluído na `main`.** A Home tem card e a aba dedicada foi integrada no PR #74. O polling fica em 1.5.1. |
| 1.4.4 | Alertas locais e fumaça estimada | Calcular a proximidade, respeitar som e vibração, guardar histórico e usar vento e focos salvos nas condições previstas. | [Alertas locais](alertas.md) sem repetição pelo mesmo foco e [estimativa de fumaça](fumaca-vento.md). | [#21](https://github.com/OldDeux/QueimadaZero/issues/21), [#25](https://github.com/OldDeux/QueimadaZero/issues/25) | **Concluído.** O push regional é responsabilidade de 1.5.6. |
| 1.4.5 | Formulário e foto do relato | Confirmar o GPS, receber descrição opcional, capturar ou selecionar foto e preparar JPEG sem EXIF de até 500 KiB com SHA-256. | Relato pronto para a fila local e [imagem tratada](foto-relato.md). | [#12](https://github.com/OldDeux/QueimadaZero/issues/12), [#27](https://github.com/OldDeux/QueimadaZero/issues/27), [#28](https://github.com/OldDeux/QueimadaZero/issues/28), [#61](https://github.com/OldDeux/QueimadaZero/issues/61), [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71) | **Concluído para o fluxo com foto.** O formulário exige foto, enquanto RF08 e as regras permitem ausência de foto. Esse limite precisa de confirmação. |
| 1.4.6 | Histórico e agrupamento de relatos | Consultar relatos próprios e reunir observações próximas no tempo e no espaço. | Tela Meus relatos e [agrupamento](agrupamento-relatos.md) alimentado por ocorrências reais. | [#14](https://github.com/OldDeux/QueimadaZero/issues/14), [#24](https://github.com/OldDeux/QueimadaZero/issues/24), [#26](https://github.com/OldDeux/QueimadaZero/issues/26) | **Em desenvolvimento.** A fila é visível, o algoritmo existe e a tela de alertas usa o histórico local pelo PR #73. O PR #76 integra o histórico de enviados no aparelho. A consulta por área para o agrupamento ainda falta. |
| 1.4.7 | Orientações respiratórias | Disponibilizar cuidados práticos e dicas para grupos de risco sem depender de rede. | Tela de orientações com conteúdo local. | [#13](https://github.com/OldDeux/QueimadaZero/issues/13) | **Concluído.** Tela e conteúdo disponíveis. |

### 1.5 Integrações e funcionamento offline

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.5.1 | Fontes ambientais e atualização | Consultar INPE e Open-Meteo, tratar falhas e atualizar automaticamente o AQI a cada cinco minutos. | [Focos públicos](focos.md), vento, AQI e atualização periódica. | [#16](https://github.com/OldDeux/QueimadaZero/issues/16), [#17](https://github.com/OldDeux/QueimadaZero/issues/17), [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) | **Concluído na `main`.** Fontes e polling de cinco minutos disponíveis. |
| 1.5.2 | Cache ambiental | Preservar horário e posição dos dados salvos e manter a consulta quando a atualização falhar. | Cache de focos, vento e AQI, com estratégia offline completa prevista. | [#18](https://github.com/OldDeux/QueimadaZero/issues/18), [#25](https://github.com/OldDeux/QueimadaZero/issues/25) | **Em desenvolvimento.** O último dado funciona como reserva. A leitura local antes da rede ainda está pendente. |
| 1.5.3 | Mapa offline | Reutilizar trechos do mapa e focos já salvos, respeitando a política do provedor. | [Mapa consultável offline](mapa-offline.md) nas áreas armazenadas. | [#19](https://github.com/OldDeux/QueimadaZero/issues/19) | **Em desenvolvimento no escopo integral.** Cache de trechos vistos entregue. O download antecipado de região mencionado no estudo de caso segue sem solução validada. |
| 1.5.4 | Fila offline e sincronização | Persistir o relato completo e repetir tentativas, removendo o item após confirmação do envio. | [Fila persistente](fila-relatos.md) e sincronização de ponta a ponta. | [#26](https://github.com/OldDeux/QueimadaZero/issues/26), [#28](https://github.com/OldDeux/QueimadaZero/issues/28), [#29](https://github.com/OldDeux/QueimadaZero/issues/29) | **Concluído na `main` quanto ao envio da fila.** O PR #75 conectou a gravação real e a remoção após confirmação. A verificação de ponta a ponta fica em 1.6.3. |
| 1.5.5 | Auth e Firestore no fluxo de relatos | Abrir sessão anônima, gravar denúncia e ocorrência no mesmo lote, recusar duplicações e ler as ocorrências permitidas. | Adaptadores do app para `denuncias` e `ocorrencias` com privacidade validada. | [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [#26](https://github.com/OldDeux/QueimadaZero/issues/26) | **Em desenvolvimento.** O [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75) integra sessão, lote e consulta por ID para verificar reenvio. A listagem por área continua pendente. |
| 1.5.6 | FCM regional | Integrar notificações segmentadas, inscrição por região, renovação de token, permissões e envio em segundo plano. | Push regional exercitado com o app fora de primeiro plano. | [#22](https://github.com/OldDeux/QueimadaZero/issues/22), [#68](https://github.com/OldDeux/QueimadaZero/issues/68) | **Pendente.** O SDK Android consta na base Firebase. Falta definir e integrar a fonte de publicação. |

### 1.6 Testes e validação

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.6.1 | Testes do app e análise estática | Cobrir casos de uso, repositórios, widgets, falhas e funcionamento offline dos recursos já implementados. | Suíte Flutter, análise no CI e [registro dos cinco cenários](testes-automatizados.md). | [#30](https://github.com/OldDeux/QueimadaZero/issues/30), [#36](https://github.com/OldDeux/QueimadaZero/issues/36) | **Concluído para a cobertura disponível.** A validação de ponta a ponta da versão final continua em 1.6.3. |
| 1.6.2 | Testes das regras do Firestore | Exercitar lote, permissões, campos, duplicidade, hash e limites de imagem em emuladores. | [Suíte de regras](../scripts/test-firestore-rules.mjs) e [configuração](../firebase.json) versionadas. | [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59) | **Concluído quanto à suíte.** O PR #75 acrescentou testes de mapeamento e do adaptador de envio. O teste de ponta a ponta permanece em 1.6.3. |
| 1.6.3 | Build e execução da versão final | Gerar o build, executar em dispositivo ou emulador, verificar o caminho principal e as condições de rede, permissões e legibilidade. | APK e build Web conforme o ambiente do projeto, com evidência de execução Android e validação em aparelho básico. | [#35](https://github.com/OldDeux/QueimadaZero/issues/35), [#70](https://github.com/OldDeux/QueimadaZero/issues/70) | **Em desenvolvimento.** Há procedimento de build, mas falta evidência para a versão final no aparelho básico. |

### 1.7 Documentação e entrega acadêmica

| Código EAP | Pacote de trabalho | Descrição | Entregável esperado | Issues ou PRs | Estado |
| --- | --- | --- | --- | --- | --- |
| 1.7.1 | Diagramas de domínio e casos de uso | Representar os modelos reais e os atores e fluxos atualizados da Unidade II. | [Diagrama de classes](diagrama-de-classes.md) e [diagrama de casos de uso](diagrama-de-casos-de-uso.md). | [#31](https://github.com/OldDeux/QueimadaZero/issues/31), [#67](https://github.com/OldDeux/QueimadaZero/issues/67) | **Concluído.** Os dois diagramas estão disponíveis na documentação da Unidade II. |
| 1.7.2 | Modelagem do Firestore | Documentar coleções, acesso, escrita em lote e correspondência com as classes Dart. | [Modelagem e mapeamento Dart](modelagem-firestore.md) com o estado da integração explícito. | [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [#26](https://github.com/OldDeux/QueimadaZero/issues/26) | **Concluído quanto ao artefato.** Mapeamento de escrita conferido com o PR #75. A conversão de leitura por área ainda é uma proposta. |
| 1.7.3 | EAP e planejamento em sprints | Organizar os pacotes e depois relacioná-los ao histórico real do projeto. | Esta EAP e o plano de sprints em documento separado. | [#33](https://github.com/OldDeux/QueimadaZero/issues/33) | **Em desenvolvimento.** EAP e [planejamento em sprints](sprints.md) disponíveis para revisão acadêmica. O [Project](https://github.com/users/marcos-grocha/projects/4) mantém o acompanhamento operacional. |
| 1.7.4 | Consolidação documental e uso de IA | Reunir as evidências de requisitos, navegação e testes, atualizar o índice e o histórico e registrar o uso real de IA. | Repositório revisado, [README](../README.md), [CHANGELOG](../CHANGELOG.md) e registro de IA. | [#31](https://github.com/OldDeux/QueimadaZero/issues/31), [#67](https://github.com/OldDeux/QueimadaZero/issues/67) | **Em desenvolvimento.** README e CHANGELOG existem. O registro de IA ainda não foi identificado nesta branch. |
| 1.7.5 | Apresentação e entrega final | Demonstrar a versão executável, defender as decisões técnicas e entregar código e documentação pelo link do repositório no Teams. | Apresentação da Unidade II, demonstração e registro da submissão. | — | **Não verificado.** O repositório não confirma a realização da apresentação ou da submissão da Unidade II. |

## Rastreabilidade

| Grupo EAP | Relação com o escopo e os requisitos | Evidência ou referência |
| --- | --- | --- |
| 1.1 | Contexto, objetivos, personas, requisitos e limites do produto. | [Escopo, seções 1 a 3 e 8](escopo.md) · [Requisitos](requisitos.md) · [Personas](personas.md) |
| 1.2 | Experiência da Unidade I e RNF01, RNF02, RNF03 e RNF10. | [Justificativas](justificativas.md) · [Navegação](navegacao.md) |
| 1.3 | Stack exigida na Unidade II, manutenibilidade e infraestrutura de teste. | [Escopo técnico](escopo.md#6-escopo-técnico) · [Arquitetura](arquitetura.md) · [README](../README.md) |
| 1.4 | RF01–RF12, classificação, agrupamento e estimativa definidos no aditivo. | [Escopo funcional](escopo.md#4-escopo-funcional) · [Diagrama de classes](diagrama-de-classes.md) |
| 1.5 | RF13–RF15, RNF04, RNF07–RNF09, autenticação, banco e push regional. | [Mapa offline](mapa-offline.md) · [Fila](fila-relatos.md) · [Modelagem](modelagem-firestore.md) |
| 1.6 | Cinco cenários automatizados, RNF05–RNF06 e execução em dispositivo ou emulador. | [Critérios de aceitação](escopo.md#10-critérios-de-aceitação) · [Testes](testes-automatizados.md) |
| 1.7 | Artefatos da Unidade II, defesa oral e entrega pelo repositório. | [Entregáveis do projeto](escopo.md#7-entregáveis-do-projeto) · [Project](https://github.com/users/marcos-grocha/projects/4) |

## Base para o planejamento em sprints

Use o código do pacote como referência para ligar issues, PRs e evidências de aceite no planejamento. Para registrar as dependências, a base Firebase de 1.3.2 antecede a integração de 1.5.5. A fila de 1.5.4 e o agrupamento real de 1.4.6 dependem dessa integração para funcionar de ponta a ponta. O FCM regional de 1.5.6 depende do identificador do aplicativo em 1.3.3. Os pacotes de validação e entrega usam as evidências produzidas pelos demais pacotes. O [planejamento em sprints](sprints.md) registra os incrementos reconstruídos e as dependências de fechamento.
