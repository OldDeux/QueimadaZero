# Requisitos e Funcionalidades — QueimadaZero

## 1. Introdução

O QueimadaZero é uma aplicação voltada ao monitoramento de queimadas, emissão de alertas e apoio à prevenção dos impactos causados pelo fogo e pela fumaça.

A proposta do aplicativo é transformar informações sobre queimadas em informações simples e úteis para a população, permitindo identificar focos próximos, receber alertas de risco e comunicar situações de fumaça observadas pelo próprio usuário.

A definição das funcionalidades e requisitos foi baseada no estudo de caso, na pesquisa realizada, no benchmark e nas personas desenvolvidas nas atividades anteriores.

A persona prioritária é Ana Maria, que representa uma usuária que precisa receber informações rápidas sobre queimadas próximas, compreender o risco da fumaça e saber quais medidas de proteção pode tomar. Joaquim Ferreira representa o uso do aplicativo por um brigadista voluntário, principalmente em situações de campo e em regiões com conexão instável.

### Acompanhamento da implementação — Unidade II

O quadro considera o código de `e68f075`, incluído no resultado do merge local, e as issues consultadas em 02/12/2026. As descrições nas seções seguintes preservam os requisitos originais. As evidências indicam o que está implementado e o que precisa de integração ou validação.

| IDs | Estado | Evidências e limites |
| --- | --- | --- |
| F01, RF01–RF03 | Concluído para dados públicos | Home, mapa, lista e painel de foco disponíveis. A camada colaborativa depende da consulta de ocorrências por área. [PR #54](https://github.com/OldDeux/QueimadaZero/pull/54) |
| F02, RF04 | Concluído | O mapa oferece camada de calor e legenda. [PR #54](https://github.com/OldDeux/QueimadaZero/pull/54) |
| F03, RF06–RF07 | Concluído para relatos com foto | A pessoa confirma o GPS. O relato é persistido e segue por lote autenticado no Firestore. [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71) · [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75) |
| RF08 | Parcialmente implementado | Câmera e galeria geram JPEG de até 500 KiB sem EXIF. O fluxo exige foto, embora o requisito a admita quando disponível e as regras aceitem sua ausência. [Foto](foto-relato.md) · [Regras](../firestore.rules) |
| F04, RF09 | Parcialmente implementado | Meus relatos lista as pendências e os envios registrados no aparelho com identificador e horário. O detalhe e a consulta remota por perfil continuam pendentes. [PR #76](https://github.com/OldDeux/QueimadaZero/pull/76) [Fila](fila-relatos.md) · [#14](https://github.com/OldDeux/QueimadaZero/issues/14) |
| F05, RF10 | Parcialmente implementado | Alertas locais usam distância, prioridade e histórico. A tela lê os alertas salvos; push regional com o app fechado continua pendente. [Alertas](alertas.md) · [PR #73](https://github.com/OldDeux/QueimadaZero/pull/73) · [#22](https://github.com/OldDeux/QueimadaZero/issues/22) |
| F06, RF11 | Concluído para o fluxo de AQI | Home e aba exibem AQI, horário e faixa. O provider atualiza a cada cinco minutos e fornece AQI à prioridade. A #17 permanece aberta no GitHub. [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) |
| F07, RF12 | Concluído | Orientações e dicas para grupos de risco são consultáveis sem rede. [PR #43](https://github.com/OldDeux/QueimadaZero/pull/43) |
| F08, RF14 | Parcialmente implementado | Tiles vistos, focos e AQI podem ser reutilizados localmente. Download antecipado de regiões e cache ambiental completo não estão implementados. [Mapa offline](mapa-offline.md) · [#18](https://github.com/OldDeux/QueimadaZero/issues/18) |
| F09, RF13 | Concluído | O app complementa o monitoramento com os focos públicos do INPE. [Focos](focos.md) · [PR #51](https://github.com/OldDeux/QueimadaZero/pull/51) |
| RF15 | Parcialmente implementado | A rede atualiza focos e AQI. O envio publica ocorrências; a leitura remota por área ainda falta. [Agrupamento](agrupamento-relatos.md) |
| RF05, RNF04 | Implementado para os controles descritos | GPS depende de autorização e pode ser desligado. A denúncia não guarda nome ou UID, e o cliente não lê a foto e a descrição. A revisão é técnica e não equivale a auditoria legal. [Localização](localizacao.md) · [Modelagem](modelagem-firestore.md) |
| RNF01 | Parcialmente implementado | A Home tem atalho direto. O caminho básico do relato tem ao menos quatro ações no app, incluindo acionar a foto, confirmar GPS e enviar. [Navegação](navegacao.md) |
| RNF02, RNF03, RNF10 | Parcialmente verificados | Tema claro, rótulos, alternativa em lista e testes de contraste e largura reduzida estão disponíveis. Fontes ampliadas, leitor de tela e uso sob sol pedem verificação prática. [Justificativas](justificativas.md) · [Testes de tema](../app/test/core/theme) |
| RNF05, RNF06 | Não verificados integralmente | A foto é processada fora da interface. O ambiente prevê builds Android e Web. Desempenho e execução da versão final em aparelho básico estão pendentes. [#70](https://github.com/OldDeux/QueimadaZero/issues/70) |
| RNF07, RNF08 | Parcialmente implementados | Timeout, estados de erro e cache preservam parte do fluxo em rede instável. Áreas sem cache e consultas novas dependem de rede. [Mapa offline](mapa-offline.md) · [Testes](testes-automatizados.md) |
| RNF09 | Implementado para o envio da fila | O app retenta quando há conexão. Em caso de recusa, só registra como já enviado se encontrar a ocorrência correspondente. A atualização do mapa colaborativo ainda depende de leitura por área. [Envio](envio-anonimo.md) |

**Aditivo e avaliação acadêmica**

- **Entrada e autenticação.** A entrada por nome da #9 é local e separada da sessão anônima usada no envio. A aceitação da combinação como tela de login acadêmica deve ser confirmada pelo grupo. [Justificativas](justificativas.md)
- **Prioridade, agrupamento e vento.** A regra classifica os fatores disponíveis e usa AQI real. A estimativa usa vento com focos salvos. O agrupamento funciona com dados demonstrativos e ainda precisa da fonte real. [Prioridade](prioridade-focos.md) · [Agrupamento](agrupamento-relatos.md) · [Fumaça](fumaca-vento.md)
- **Firebase, duplicidade e sincronização.** O PR #59 integrou regras e índices. O PR #75 ligou sessão anônima, lote, foto e verificação de reenvio à fila. [Modelagem](modelagem-firestore.md)
- **Testes.** Cinco cenários acadêmicos, testes Flutter e suíte de regras estão versionados. A execução final no dispositivo é uma verificação separada. [Testes automatizados](testes-automatizados.md)

---

## 2. Funcionalidades

### F01 — Mapa de focos de queimada

**Descrição:**  
O aplicativo deverá permitir que o usuário acesse um mapa contendo os focos de queimadas identificados e visualize a localização aproximada das ocorrências.

**Necessidade do usuário atendida:**  
Permitir que moradores, brigadistas, bombeiros e agentes ambientais identifiquem rapidamente onde existem focos de queimadas.

**Justificativa:**  
O mapa transforma dados de localização em uma informação visual e facilita a identificação das ocorrências.

**Prioridade:** Essencial.

---

### F02 — Mapa de calor e indicação visual de risco

**Descrição:**  
O aplicativo deverá apresentar uma representação visual das regiões de maior concentração ou atenção relacionada às queimadas por meio de um mapa de calor.

**Necessidade do usuário atendida:**  
Permitir que o usuário compreenda rapidamente quais regiões apresentam maior concentração ou atenção relacionada às queimadas.

**Justificativa:**  
A representação visual facilita a interpretação das informações apresentadas pelo aplicativo.

**Prioridade:** Essencial.

---

### F03 — Registro de ocorrência de fumaça

**Descrição:**  
O aplicativo deverá permitir que o usuário registre uma situação de fumaça ou possível queimada observada em sua região.

**Necessidade do usuário atendida:**  
Permitir que moradores e brigadistas contribuam com informações sobre ocorrências observadas.

**Justificativa:**  
O registro realizado pelos usuários complementa os dados públicos e permite a comunicação de situações observadas diretamente pela população.

**Prioridade:** Essencial.

---

### F04 — Consulta de relatos realizados

**Descrição:**  
O aplicativo deverá permitir que o usuário consulte os registros de ocorrências de fumaça realizados anteriormente por ele.

**Necessidade do usuário atendida:**  
Permitir que o usuário acompanhe os relatos realizados.

**Justificativa:**  
A consulta dos registros permite que o usuário tenha acesso ao histórico de suas contribuições no aplicativo.

**Prioridade:** Importante.

---

### F05 — Alertas de proximidade

**Descrição:**  
O aplicativo deverá enviar alertas quando uma ocorrência de queimada estiver próxima da localização do usuário, considerando as permissões e configurações disponíveis.

**Necessidade do usuário atendida:**  
Avisar o usuário sobre uma situação de risco próxima sem que ele precise procurar manualmente essa informação no aplicativo.

**Justificativa:**  
O alerta permite que o usuário tenha acesso rápido a informações sobre possíveis situações de risco em sua região.

**Prioridade:** Essencial.

---

### F06 — Informações sobre qualidade do ar

**Descrição:**  
O aplicativo deverá apresentar informações relacionadas à qualidade do ar e à exposição à fumaça.

**Necessidade do usuário atendida:**  
Permitir que o usuário compreenda melhor as condições do ar durante situações relacionadas às queimadas.

**Justificativa:**  
As informações sobre qualidade do ar complementam os dados sobre a localização das queimadas e ajudam o usuário a compreender os possíveis impactos da fumaça.

**Prioridade:** Importante.

---

### F07 — Dicas e orientações de proteção

**Descrição:**  
O aplicativo deverá disponibilizar orientações sobre medidas de proteção que podem ser adotadas durante situações de fumaça ou risco de queimada.

**Necessidade do usuário atendida:**  
Orientar o usuário sobre cuidados que podem ser adotados diante de situações de fumaça ou queimadas.

**Justificativa:**  
Além de informar sobre a existência de uma ocorrência, o aplicativo deve disponibilizar orientações que ajudem o usuário a agir diante da situação.

**Prioridade:** Importante.

---

### F08 — Consulta de informações previamente armazenadas

**Descrição:**  
O aplicativo deverá permitir a consulta de informações previamente armazenadas no dispositivo quando não houver conexão com a internet.

**Necessidade do usuário atendida:**  
Permitir que usuários em áreas rurais ou com conexão instável continuem consultando informações que já tenham sido carregadas anteriormente.

**Justificativa:**  
O estudo de caso considera situações de conectividade limitada. A consulta de informações previamente armazenadas permite que parte do conteúdo continue acessível mesmo durante uma indisponibilidade temporária da conexão.

**Prioridade:** Importante.

---

### F09 — Utilização de dados públicos de queimadas

**Descrição:**  
O aplicativo deverá utilizar dados públicos de focos de queimadas para complementar as informações apresentadas no mapa.

**Necessidade do usuário atendida:**  
Permitir o acesso a informações sobre ocorrências mesmo em regiões com poucos relatos realizados pelos usuários.

**Justificativa:**  
A utilização de dados públicos complementa os relatos da comunidade e amplia a quantidade de informações disponíveis no aplicativo.

**Prioridade:** Essencial.

---

## 3. Requisitos Funcionais

Os requisitos funcionais representam as ações e comportamentos que o sistema deverá oferecer ao usuário ou executar para disponibilizar as funcionalidades definidas para o QueimadaZero.

### RF01 — Acessar o mapa

O sistema deve permitir que o usuário acesse a tela do mapa de queimadas.

### RF02 — Visualizar focos de queimadas

O sistema deve apresentar os focos de queimadas disponíveis no mapa, indicando sua localização aproximada.

### RF03 — Consultar informações de um foco

O sistema deve permitir que o usuário selecione um foco apresentado no mapa e consulte as informações disponíveis sobre a ocorrência.

### RF04 — Visualizar mapa de calor

O sistema deve permitir que o usuário visualize o mapa de calor com a indicação visual das regiões de maior concentração ou atenção relacionada às queimadas.

### RF05 — Visualizar localização do usuário

O sistema deve permitir que o usuário visualize sua localização no mapa, mediante autorização para utilização da localização do dispositivo.

### RF06 — Registrar ocorrência de fumaça

O sistema deve permitir que o usuário registre uma ocorrência de fumaça ou possível queimada.

### RF07 — Informar localização da ocorrência

O sistema deve permitir que o usuário informe a localização da ocorrência ou utilize a localização do dispositivo para associá-la ao registro, mediante autorização.

### RF08 — Adicionar imagem à ocorrência

O sistema deve permitir que o usuário adicione uma imagem ao registro da ocorrência, quando disponível.

### RF09 — Consultar relatos realizados

O sistema deve permitir que o usuário consulte os registros de ocorrências realizados anteriormente por ele.

### RF10 — Receber alerta de proximidade

O sistema deve enviar uma notificação ao usuário quando uma ocorrência relevante estiver próxima de sua localização, considerando as permissões e configurações disponíveis.

### RF11 — Consultar informações sobre qualidade do ar

O sistema deve permitir que o usuário consulte informações disponíveis relacionadas à qualidade do ar e à exposição à fumaça.

### RF12 — Consultar orientações de proteção

O sistema deve permitir que o usuário acesse orientações de proteção relacionadas a situações de fumaça e queimadas.

### RF13 — Utilizar dados públicos

O sistema deve utilizar dados públicos de focos de queimadas para complementar as informações apresentadas pelo aplicativo.

### RF14 — Consultar informações armazenadas

O sistema deve permitir que o usuário consulte informações previamente armazenadas no dispositivo quando não houver conexão disponível.

### RF15 — Atualizar informações

O sistema deve atualizar as informações de focos e ocorrências quando houver conexão disponível.

---

## 4. Requisitos Não Funcionais

### RNF01 — Usabilidade

O aplicativo deve permitir que as principais funcionalidades, especialmente a consulta do mapa e o registro de uma ocorrência, sejam acessadas em poucos passos.

### RNF02 — Acessibilidade

O aplicativo deve utilizar textos legíveis, áreas de toque adequadas e elementos compatíveis com os recursos de acessibilidade disponíveis no sistema operacional.

### RNF03 — Contraste visual

A interface deve apresentar contraste suficiente para facilitar a leitura das informações apresentadas pelo aplicativo, inclusive em ambientes externos.

### RNF04 — Segurança e privacidade (LGPD)

O aplicativo deve solicitar autorização para utilização da localização e utilizar essa informação somente para as finalidades necessárias ao funcionamento das funcionalidades relacionadas à localização, respeitando os princípios da Lei Geral de Proteção de Dados (LGPD).

### RNF05 — Desempenho

O aplicativo deve apresentar as principais informações em tempo adequado e evitar recursos excessivamente pesados que possam prejudicar seu funcionamento em smartphones com menor capacidade de processamento.

### RNF06 — Compatibilidade

O aplicativo deve ser desenvolvido prioritariamente para smartphones Android e considerar dispositivos com diferentes capacidades de processamento.

### RNF07 — Conectividade

O aplicativo deve considerar situações de conexão instável ou inexistente, especialmente em regiões onde o acesso à internet possa ser limitado.

### RNF08 — Funcionamento offline

O aplicativo deve permitir a consulta de informações previamente armazenadas quando não houver conexão disponível.

### RNF09 — Sincronização

Quando a conexão estiver disponível novamente, o aplicativo deve atualizar as informações armazenadas localmente.

### RNF10 — Legibilidade

O aplicativo deve apresentar textos e informações de forma legível, inclusive quando o usuário utilizar tamanhos de fonte maiores disponibilizados pelo sistema operacional.

---

## 5. CRUD

Para representar o CRUD do sistema, será utilizado como exemplo o **registro de ocorrência de fumaça**.

| Operação | Aplicação no QueimadaZero |
|---|---|
| **Create** | O usuário cria um novo registro de ocorrência de fumaça. |
| **Read** | O usuário consulta os registros de ocorrências realizados por ele. |
| **Update** | Não é considerado essencial no fluxo inicial do sistema. |
| **Delete** | O usuário poderá excluir um registro próprio quando essa operação estiver prevista pelas regras do sistema. |

### Justificativa do Update

A alteração não é considerada essencial para o fluxo inicial porque o registro representa uma situação observada pelo usuário em determinado momento. Alterações posteriores podem modificar as informações originalmente registradas.

Caso seja identificada a necessidade de corrigir informações, essa operação poderá ser adicionada em uma etapa futura do projeto.

### Justificativa do Delete

A exclusão pode ser disponibilizada para permitir que o usuário remova um registro próprio quando necessário, respeitando as regras de funcionamento e privacidade definidas para o aplicativo.

---

## 6. Priorização das Funcionalidades

### Essenciais

- **F01 — Mapa de focos de queimada**
- **F02 — Mapa de calor e indicação visual de risco**
- **F03 — Registro de ocorrência de fumaça**
- **F05 — Alertas de proximidade**
- **F09 — Utilização de dados públicos de queimadas**

Essas funcionalidades estão diretamente relacionadas à proposta principal do QueimadaZero: apresentar informações sobre queimadas, identificar situações de risco, alertar usuários e permitir a contribuição da população.

### Importantes

- **F04 — Consulta de relatos realizados**
- **F06 — Informações sobre qualidade do ar**
- **F07 — Dicas e orientações de proteção**
- **F08 — Consulta de informações previamente armazenadas**

Essas funcionalidades complementam as funções principais e aumentam a utilidade do aplicativo para os usuários.

### Secundárias

No escopo atual, não foram definidas funcionalidades secundárias específicas. Novas funcionalidades poderão ser identificadas nas próximas etapas do projeto.

---

## 7. Relação com as Personas

### Ana Maria

As funcionalidades que possuem maior relação com a persona Ana Maria são:

- F01 — Mapa de focos de queimada;
- F02 — Mapa de calor e indicação visual de risco;
- F05 — Alertas de proximidade;
- F06 — Informações sobre qualidade do ar;
- F07 — Dicas e orientações de proteção;
- F03 — Registro de ocorrência de fumaça.

Esses recursos permitem que a usuária tenha acesso a informações sobre queimadas próximas, compreenda melhor a situação e consulte orientações relacionadas à fumaça.

### Joaquim Ferreira

As funcionalidades relacionadas ao perfil de Joaquim incluem:

- F01 — Mapa de focos de queimada;
- F02 — Mapa de calor e indicação visual de risco;
- F03 — Registro de ocorrência de fumaça;
- F04 — Consulta de relatos realizados;
- F08 — Consulta de informações previamente armazenadas;
- F09 — Utilização de dados públicos de queimadas.

Esses recursos estão relacionados à necessidade de acompanhar e registrar ocorrências, inclusive em situações de campo e em locais com conexão instável.

---

## 8. Funcionalidade Mais Importante

A funcionalidade considerada mais importante é a **F05 — Alertas de proximidade**.

O principal motivo é que o alerta permite que o usuário seja informado sobre uma ocorrência de risco próxima sem precisar procurar manualmente essa informação no aplicativo.

Dessa forma, o QueimadaZero não apenas apresenta informações sobre queimadas, mas também pode comunicar uma situação relevante ao usuário de forma mais direta, permitindo que ele tenha conhecimento do risco e possa tomar medidas preventivas.

---

## 9. Relação com o Problema e a Pesquisa

As funcionalidades e requisitos definidos estão relacionados ao problema identificado no estudo de caso: a dificuldade de obter rapidamente informações sobre focos de queimadas, fumaça e possíveis riscos para a população.

A pesquisa realizada anteriormente mostrou a necessidade de transformar informações sobre queimadas em conteúdos mais compreensíveis para os usuários, além de disponibilizar informações atualizadas e orientações relacionadas à proteção.

O benchmark demonstrou a utilização de mapas e informações sobre ocorrências em soluções relacionadas ao monitoramento de queimadas. O QueimadaZero busca combinar dados públicos com relatos realizados pelos próprios usuários e informações relacionadas à proteção contra a fumaça.

Dessa forma, as funcionalidades propostas procuram atender às necessidades identificadas nas pesquisas e nas personas, mantendo o foco em identificar ocorrências, informar sobre riscos, permitir a participação dos usuários e fornecer orientações.

---

## 10. Considerações Finais

A definição das funcionalidades e requisitos estabelece uma base para o desenvolvimento do QueimadaZero.

O conjunto priorizado concentra-se principalmente em quatro necessidades: visualizar onde existem queimadas, identificar situações de maior atenção, receber informações sobre riscos próximos e permitir que a população registre ocorrências observadas.

Os requisitos funcionais descrevem as ações que o sistema deverá disponibilizar para atender a essas necessidades, enquanto os requisitos não funcionais definem características relacionadas à usabilidade, acessibilidade, segurança, desempenho, compatibilidade e conectividade.

A partir desses requisitos, as próximas etapas do projeto poderão utilizar as funcionalidades essenciais como base para o desenvolvimento das telas, fluxos de navegação e implementação técnica do aplicativo.
