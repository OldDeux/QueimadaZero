# Escopo do projeto — QueimadaZero

## 1. Contextualização do projeto

As queimadas afetam áreas urbanas e rurais. O vento pode levar fumaça para longe do incêndio, dificultando que moradores identifiquem a origem e avaliem o risco. Em campo, sol forte, pouca atenção disponível e conexão instável também dificultam o acesso à informação. Pessoas com doenças respiratórias precisam de avisos claros e de orientações práticas para reduzir a exposição. [Estudo de caso](estudo-de-caso.md) · [Pesquisa](pesquisa.md)

O QueimadaZero reúne focos detectados pelo INPE, medições de qualidade do ar e, no escopo da integração colaborativa, relatos da população. O aplicativo oferece mapa, alertas e orientações de proteção para ajudar a pessoa a decidir o que fazer diante da fumaça. Também permite preparar e guardar um relato durante a falta de sinal. [Requisitos](requisitos.md)

O estado indicado neste documento considera o código da branch `docs/documentacao-unidade-2` com a `main` em `2075307`, as issues e os PRs consultados em 02/12/2026 e o Project da Unidade II. A situação de cada módulo considera a funcionalidade disponível no código. A coluna de issues serve para rastrear o trabalho, inclusive quando uma issue aberta já tem entrega parcial. [Project da Unidade II](https://github.com/users/marcos-grocha/projects/4)

## 2. Objetivos

**Objetivo geral.** Apoiar a prevenção dos impactos das queimadas e da fumaça com um aplicativo móvel que permita consultar focos, acompanhar a qualidade do ar, receber avisos de proximidade e contribuir com relatos anônimos.

**Objetivos específicos**

- Apresentar focos e áreas de atenção em um mapa legível, com localização aproximada, horário, distância e nível de risco quando disponíveis.
- Mostrar a qualidade do ar e fornecer orientações de proteção adequadas a pessoas com maior sensibilidade respiratória.
- Dar à pessoa controle sobre o uso da localização e permitir confirmar a posição de um relato antes de guardá-lo.
- Manter consultas possíveis com os dados já salvos e guardar relatos sem internet para sincronização posterior.
- Usar relatos e dados públicos para identificar ocorrências relacionadas e evitar registros e alertas repetidos.
- Avisar sobre focos e fumaça próxima, incluindo a estimativa baseada no último vento disponível quando a atualização externa falhar.

## 3. Público-alvo

| Persona | Necessidades e resposta do aplicativo |
| --- | --- |
| **Ana Maria**, persona prioritária | Moradora de área urbana com problema respiratório crônico. Precisa entender se há risco perto dela e o que fazer. Mapa, distância do foco, card de qualidade do ar e orientações ajudam a decidir se deve fechar janelas, evitar atividades ao ar livre ou mudar o trajeto. A proposta inclui aviso sonoro e vibratório e controle da localização. |
| **Joaquim Ferreira** | Brigadista voluntário que atua em locais com sinal instável. Precisa de consulta rápida em tela de alto contraste, funcionamento em aparelho simples e um fluxo curto de foto e GPS. O mapa salvo e a fila local sustentam parte desse uso. A sincronização com o Firestore é necessária para compartilhar os relatos de campo. |

O estudo de caso também inclui moradores de áreas rurais e urbanas, bombeiros, agentes ambientais e pessoas com doenças respiratórias. Para os profissionais, a informação é complementar aos sistemas oficiais. [Personas](personas.md) · [Estudo de caso](estudo-de-caso.md)

## 4. Escopo funcional

| Módulo | Objetivo e funcionalidades previstas | Estado na base analisada |
| --- | --- | --- |
| Identificação local | Identificar a pessoa na entrada do app pelo nome, mantendo o relato anônimo. | **Implementado no aparelho.** Entrada, validação, armazenamento do nome e saída nas configurações. O perfil local é independente da sessão anônima do Firebase. |
| Focos e mapa | Exibir focos do INPE, detalhes, mapa de calor e focos próximos. | **Implementado para dados públicos.** Mapa, mapa de calor, lista, atualização, cache de focos e tratamento de falhas disponíveis. A fonte colaborativa ainda depende da #26. |
| Mapa offline | Consultar regiões e focos em locais sem sinal. | **Parcial em relação ao estudo de caso.** O app reutiliza os trechos já visualizados e os focos da última busca. Não há seleção ou download antecipado de uma região inteira. |
| Prioridade dos focos | Ordenar focos usando distância, ocupação do solo, risco, AQI e quantidade de relatos. | **Parcial.** A regra pondera os fatores disponíveis. O provider de AQI da prioridade devolve `null`, e a contagem a partir de relatos reais depende da #26. |
| Qualidade do ar | Mostrar AQI e orientação na Home, consultar a qualidade do ar e atualizar a cada cinco minutos. | **Parcial.** O card usa Open-Meteo e pode mostrar a última medição próxima se a consulta falhar. A aba dedicada e o polling estão no PR #72, ainda aberto na consulta. |
| Geolocalização | Consultar a posição com autorização e permitir desativar o rastreamento. | **Implementado.** O controle fica nas configurações e a tela de relato exige confirmação do GPS antes de enfileirar. |
| Alertas e notificações | Avisar sobre focos ou fumaça estimada próximos, com histórico, som, vibração e push regional em segundo plano. | **Parcial.** O alerta local, a deduplicação e o histórico local estão implementados. A entrega via FCM regional continua na #22. |
| Denúncia anônima | Registrar foto, posição confirmada, descrição opcional e horário, sem nome ou UID nos documentos remotos. | **Parcial.** O formulário prepara e guarda o relato. O PR #59 integrou a base Firebase e as regras. A sessão anônima no app e a gravação real ainda dependem da #26. |
| Fotografia | Capturar ou selecionar uma imagem, preparar o JPEG, retirar EXIF e identificar duplicatas. | **Implementado localmente.** A foto tratada tem até 500 KiB, e o SHA-256 dos bytes é usado como identificador. A proteção remota está prevista nas regras integradas. |
| Fila e sincronização | Guardar o relato completo offline e reenviar ao restabelecer a conexão, sem criar duplicatas. | **Parcial.** Fila persistente e controle de tentativas disponíveis. A confirmação e a retirada da fila funcionam com o repositório de demonstração. A sincronização real depende da #26. |
| Histórico de relatos | Consultar os relatos próprios e acompanhar seu estado. | **Parcial.** A tela mostra os itens na fila. O histórico completo de relatos enviados e seus estados segue pendente na #14. |
| Agrupamento | Reunir relatos relacionados por posição e horário e associá-los a focos próximos quando possível. | **Parcial.** O algoritmo foi implementado e pode ser exercitado com dados de demonstração. A leitura real de `ocorrencias` depende da #26. |
| Estimativa de fumaça | Estimar o deslocamento quando os focos não forem atualizados e usar o resultado nos alertas locais. | **Implementado sob condições.** Usa focos salvos, vento da última consulta e tempo decorrido. Sem vento válido ou sem dados salvos, o app não produz a estimativa. |
| Orientações respiratórias | Exibir recomendações práticas e dicas para grupos de risco. | **Implementado.** O conteúdo local pode ser consultado sem internet. |

## 5. Escopo não funcional

| Área | Requisito ou condição de qualidade |
| --- | --- |
| Usabilidade, acessibilidade e legibilidade | Oferecer ações principais visíveis e de acesso rápido, textos legíveis com fonte ampliada, áreas de toque adequadas e estados compreensíveis. O modo claro prioriza alto contraste. O mapa de calor usa gradiente laranja a vermelho e as informações de risco também têm rótulos. RNF01, RNF02, RNF03 e RNF10. |
| Desempenho e compatibilidade | Priorizar smartphones Android, inclusive aparelhos básicos, com processamento de imagem fora da interface e sem depender de recursos pesados. Há build Web para teste e demonstração. A execução da versão final em aparelho básico permanece como validação da #70. RNF05 e RNF06. |
| Privacidade e segurança | Solicitar localização conforme a finalidade, respeitar a opção de desligar o rastreamento, remover EXIF e limitar o acesso aos detalhes dos relatos. O nome fica no dispositivo. As regras do Firebase exigem sessão anônima na criação e recusam campos fora do esquema, inclusive UID. RNF04. |
| Disponibilidade e tratamento de falhas | Tratar timeout e erros de rede, informar falhas de atualização e indicar quando os dados exibidos vêm do cache. Dados antigos devem manter o horário da medição ou da consulta. RNF07 e RF15. |
| Offline e sincronização | Consultar conteúdo salvo, manter relatos completos na fila e retomar o envio quando houver conexão e a integração remota estiver disponível. RNF08 e RNF09. |
| Manutenibilidade e testabilidade | Separar o domínio das fontes externas, injetar implementações por contratos, versionar mudanças e cobrir cenários críticos com testes automatizados. A avaliação pede cinco cenários, documentados no repositório. |

## 6. Escopo técnico

| Tecnologia ou decisão | Aplicação e limite atual |
| --- | --- |
| Flutter e Dart, Clean Architecture e Riverpod | App organizado por feature. O domínio concentra regras e contratos, a camada de dados integra fontes e a apresentação liga os casos de uso às telas com providers. [Arquitetura](arquitetura.md) |
| Firebase Core, Google Services e Firebase Authentication | O PR #59 integrou a inicialização do Firebase no Android e na Web e a configuração Android. O provedor anônimo é parte do contrato das regras e dos testes. O app ainda precisa abrir essa sessão no fluxo real. [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59) |
| Cloud Firestore | Regras e índices definidos para `denuncias` e `ocorrencias`. O mesmo hash identifica a escrita em lote. Fotos e descrições ficam privadas. A #26 deve conectar os contratos Dart à gravação e à leitura de ocorrências. [Modelagem do Firestore](modelagem-firestore.md) |
| Firebase Cloud Messaging | SDK nativo incluído no build Android. A inscrição por região, a renovação de tokens, o envio e a recepção em segundo plano dependem da #22. |
| INPE, Open-Meteo e OpenStreetMap | O app consulta focos no INPE, usa Open-Meteo para vento e qualidade do ar e usa tiles do OpenStreetMap na camada de mapa. [Focos](focos.md) · [Fumaça pelo vento](fumaca-vento.md) · [Mapa offline](mapa-offline.md) |
| Persistência local e Offline First | SharedPreferences guarda preferências, fila e dados locais do aplicativo. O mapa usa cache de tiles. A fila grava primeiro no dispositivo. Para focos e AQI, a última medição funciona como reserva quando a consulta falha. O cache ambiental completo com leitura local antes da rede continua na #18. |
| Testes e ferramentas de desenvolvimento | Flutter Test cobre domínio, repositórios e telas. O Firebase Emulator Suite isola os testes de regras. Docker Compose fornece os ambientes Flutter e Android, e o GitHub Actions executa análise e testes. [Testes automatizados](testes-automatizados.md) · [CI](../.github/workflows/ci.yml) · [README](../README.md) |

## 7. Entregáveis do projeto

| Entregável | Estado e referência |
| --- | --- |
| Aplicativo, código-fonte e builds | Código versionado e builds Android debug e Web previstos no ambiente Docker. A validação do produto final inclui as integrações ainda pendentes e a execução em dispositivo ou emulador. [README](../README.md) |
| Descoberta, requisitos e design | Estudo de caso, pesquisa, benchmark, requisitos, personas, justificativas e protótipos de baixa e alta fidelidade disponíveis. [Estudo de caso](estudo-de-caso.md) · [Pesquisa](pesquisa.md) · [Benchmark](benchmark.md) · [Requisitos](requisitos.md) · [Personas](personas.md) · [Justificativas](justificativas.md) · [Protótipo de baixa fidelidade](prototipoBaixaFidelidade.pdf) · [Protótipo de alta fidelidade](prototipoAltaFidelidade.pdf) |
| Diagramas de casos de uso | A versão atualizada com as regras da Unidade II ainda precisa ser consolidada como artefato identificável no repositório. |
| Diagramas de classes | Disponíveis na branch de documentação. Apresentam entidades e relações com base no código. [Diagrama de classes](diagrama-de-classes.md) |
| Banco de dados e mapeamento Dart | Documento disponível. Descreve coleções, regras e mapeamento previsto para a #26. [Modelagem do Firestore](modelagem-firestore.md) |
| Fluxo de navegação | Disponível. A conferência com a versão final deve incluir os fluxos adicionados pelos últimos PRs. [Navegação](navegacao.md) |
| Escopo, EAP e planejamento em sprints | Escopo registrado neste arquivo. Há planejamento operacional no Project e no histórico da #33. A EAP e o planejamento em sprints como artefatos acadêmicos serão produzidos separadamente. [Project da Unidade II](https://github.com/users/marcos-grocha/projects/4) |
| Registro de uso de IA | O enunciado pede o registro. Ainda não há um documento específico identificado nesta branch. |
| README, CHANGELOG e testes | Disponíveis, com arquivo de acompanhamento dos cenários de teste e mudanças versionadas. O grupo deve conferir as contribuições e os registros finais antes da entrega. [README](../README.md) · [CHANGELOG](../CHANGELOG.md) · [Testes automatizados](testes-automatizados.md) |
| Entrega acadêmica | Código e documentação no mesmo repositório da Unidade I, link na atividade da Unidade II no Teams e demonstração executável na apresentação. |

## 8. Fora do escopo

- O estudo de caso define o QueimadaZero como apoio à consulta e à prevenção. O produto não substitui sistemas oficiais de combate, fiscalização ou atendimento de emergências. [Estudo de caso](estudo-de-caso.md)
- A edição remota de um relato não é essencial ao fluxo inicial segundo o CRUD documentado. A exclusão de um relato próprio aparece como possibilidade condicionada a regras futuras. As regras atuais recusam atualização e exclusão pelo cliente. O grupo precisa validar o tratamento dessas operações para a avaliação. [CRUD previsto](requisitos.md#5-crud) · [Modelagem do Firestore](modelagem-firestore.md)
- iOS aparece como possibilidade futura nas justificativas. A compatibilidade e os testes desta entrega priorizam Android. O grupo deve confirmar qualquer ampliação do alvo de entrega. [Justificativas](justificativas.md)

O envio real, a leitura de ocorrências, o AQI completo, o push regional e a validação em aparelho básico são partes do escopo previsto, embora ainda tenham trabalho pendente.

## 9. Premissas, restrições e dependências

| Tipo | Condição e efeito no escopo |
| --- | --- |
| Premissa de operação | Atualização de focos, vento e AQI depende das APIs e de conexão. Em falha, o app usa dados armazenados quando disponíveis. O envio remoto e a recepção de push dependem de rede. |
| Requisito de privacidade | A posição depende da permissão do sistema e da opção de rastreamento. A captura depende de acesso à câmera ou à fonte de imagem escolhida. O relato guarda a posição confirmada de quem viu a fumaça, que pode estar distante do incêndio. |
| Restrição do mapa | O provedor atual permite reutilizar os tiles vistos. O pedido do estudo de caso por download antecipado de uma área inteira não é atendido por esse cache. Para cumprir esse ponto com download de regiões, o grupo precisa avaliar outra fonte de tiles e validar seus termos. [Mapa offline](mapa-offline.md) |
| Restrição do Firebase | A decisão do PR #59 foi usar fotos de até 500 KiB como bytes no Firestore, com indexação desabilitada nesse campo, para manter o projeto no Spark. A descrição da #26 e as justificativas antigas mencionam Storage. O envio regional ainda precisa de uma fonte de publicação compatível com o plano adotado. [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59) · [#22](https://github.com/OldDeux/QueimadaZero/issues/22) |
| Diferença entre formulário e esquema | RF08 admite anexar imagem quando disponível, e as regras aceitam denúncia sem foto. O fluxo atual exige foto e posição confirmada para enfileirar. O grupo precisa decidir como tratar o registro sem imagem e seu identificador. [Requisitos](requisitos.md#rf08--adicionar-imagem-à-ocorrência) · [Fila](fila-relatos.md) |
| Dependência de integração | A #26 depende da base da #8, já incorporada, e habilita o envio real, a recuperação dos itens da fila e a leitura para agrupamento e mapa. O histórico remoto de denúncias próprias exige uma estratégia compatível com a privacidade, pois a leitura cliente de `denuncias` é bloqueada. |
| Dependência acadêmica | A avaliação exige Flutter, Dart, Firebase Authentication e banco de dados, além da tela de login e da navegação ligada aos protótipos. O nome local da #9 atende à decisão registrada pela equipe para a entrada. O grupo precisa confirmar com a docente a aceitação dessa tela junto à autenticação anônima que ainda será acionada na #26. [Justificativas](justificativas.md) |
| Dependência do FCM | A #22 depende da definição do identificador definitivo do app (#68), das permissões de notificação e de um mecanismo de envio. A equipe também acompanha o endurecimento de chaves e App Check na #69. [#68](https://github.com/OldDeux/QueimadaZero/issues/68) · [#69](https://github.com/OldDeux/QueimadaZero/issues/69) |

## 10. Critérios de aceitação

São critérios para verificar a entrega final. As referências indicam onde há suporte ou evidência parcial. O resultado deve ser registrado no ambiente da demonstração.

| Entrega | Verificação |
| --- | --- |
| Execução e navegação | Compilar e abrir em Android ou emulador. Conferir entrada, Home, mapa, relatos, orientações, alertas e configurações contra o protótipo. Repetir a validação em aparelho básico conforme #70. |
| Mapa, dados públicos e offline | Consultar foco e detalhes com rede. Reabrir a área já visualizada sem rede e conferir os dados salvos e a indicação de desatualização. Simular timeout e erro HTTP do INPE e verificar que o app continua utilizável. |
| Qualidade do ar | Conferir AQI e faixa exibida para a posição usada. Simular falha e verificar se o app mostra uma medição próxima salva, com o horário, ou informa que está indisponível. Verificar separadamente a aba dedicada e a atualização a cada cinco minutos. |
| Relato, localização e sincronização | Confirmar a posição, preparar imagem e registrar sem rede. Fechar e reabrir para verificar a fila. Reconectar e verificar o envio real em lote com os mesmos dados, horário original e foto de até 500 KiB, e a retirada do item confirmado. |
| Segurança e duplicidade | Confirmar que apenas a sessão prevista cria o lote válido, que os documentos não contêm UID, que cliente algum lê a denúncia privada e que reenvio com o mesmo ID é recusado. |
| Alertas, agrupamento e estimativa | Conferir alerta local único por foco ao mudar de posição, som e vibração conforme as preferências e uso da fumaça estimada quando houver dados salvos e vento válido. Verificar agrupamento com as ocorrências reais e demonstrar o push regional em segundo plano após a #22. |
| Documentação e testes | Conferir os artefatos exigidos, o mapeamento Dart e Firestore e a versão dos protótipos. Executar a suíte dos cinco cenários acadêmicos, a análise e os testes de regras adequados à versão demonstrada. |

## 11. Rastreabilidade

Os identificadores RF e RNF vêm do [documento de requisitos](requisitos.md). Os pontos específicos do aditivo e da avaliação aparecem pelo nome quando não têm um identificador próprio.

| Módulo ou entrega | Requisito associado | Issue ou PR | Documento relacionado | Estado |
| --- | --- | --- | --- | --- |
| Entrada, perfil e controle de GPS | Tela de login da avaliação, RF05, RNF04 | [#9](https://github.com/OldDeux/QueimadaZero/issues/9), [#20](https://github.com/OldDeux/QueimadaZero/issues/20) | [Navegação](navegacao.md), [localização](localizacao.md) | Perfil local e rastreamento implementados. Sessão Auth no app pendente. |
| Focos, mapa de calor e cache | RF01–RF04, RF13–RF15, RNF08 | [#11](https://github.com/OldDeux/QueimadaZero/issues/11), [#16](https://github.com/OldDeux/QueimadaZero/issues/16), [#19](https://github.com/OldDeux/QueimadaZero/issues/19) | [Focos](focos.md), [mapa offline](mapa-offline.md) | Focos públicos e cache disponíveis. Download de região e camada colaborativa têm limites. |
| Prioridade e agrupamento | RF03 e classificação e agrupamento do aditivo | [#23](https://github.com/OldDeux/QueimadaZero/issues/23), [#24](https://github.com/OldDeux/QueimadaZero/issues/24), [#26](https://github.com/OldDeux/QueimadaZero/issues/26) | [Prioridade](prioridade-focos.md), [agrupamento](agrupamento-relatos.md) | Algoritmos implementados. AQI e dados reais de relatos ainda precisam ser ligados. |
| AQI e dados ambientais | RF11, RF14–RF15 e polling do aditivo | [#10](https://github.com/OldDeux/QueimadaZero/issues/10), [#17](https://github.com/OldDeux/QueimadaZero/issues/17), [#18](https://github.com/OldDeux/QueimadaZero/issues/18), [PR #72](https://github.com/OldDeux/QueimadaZero/pull/72) | [Navegação](navegacao.md), [diagrama de classes](diagrama-de-classes.md) | Home e cache de reserva implementados. Polling e aba ainda em PR na consulta. |
| Alertas e vento | RF10 e push regional e estimativa do aditivo | [#21](https://github.com/OldDeux/QueimadaZero/issues/21), [#22](https://github.com/OldDeux/QueimadaZero/issues/22), [#25](https://github.com/OldDeux/QueimadaZero/issues/25) | [Alertas](alertas.md), [fumaça pelo vento](fumaca-vento.md) | Alertas locais e estimativa implementados. FCM regional pendente. |
| Denúncia, foto e fila | RF06–RF08, RNF04, RNF07–RNF09 | [#8](https://github.com/OldDeux/QueimadaZero/issues/8), [#12](https://github.com/OldDeux/QueimadaZero/issues/12), [#26](https://github.com/OldDeux/QueimadaZero/issues/26), [#27](https://github.com/OldDeux/QueimadaZero/issues/27), [#28](https://github.com/OldDeux/QueimadaZero/issues/28), [#29](https://github.com/OldDeux/QueimadaZero/issues/29) | [Foto](foto-relato.md), [fila](fila-relatos.md), [Firestore](modelagem-firestore.md) | Captura, confirmação, hash e fila implementados. Envio real e deduplicação de ponta a ponta pendentes. |
| Histórico próprio | RF09 | [#14](https://github.com/OldDeux/QueimadaZero/issues/14) | [Fila](fila-relatos.md) | A fila é consultável. Histórico de enviados pendente. |
| Dicas respiratórias | RF12 | [#13](https://github.com/OldDeux/QueimadaZero/issues/13) | [Requisitos](requisitos.md#rf12--consultar-orientações-de-proteção) | Conteúdo local disponível. |
| Testes, builds e validação | Cinco cenários automatizados, execução do app, RNF05–RNF06 | [#30](https://github.com/OldDeux/QueimadaZero/issues/30), [#35](https://github.com/OldDeux/QueimadaZero/issues/35), [#36](https://github.com/OldDeux/QueimadaZero/issues/36), [#70](https://github.com/OldDeux/QueimadaZero/issues/70) | [Testes](testes-automatizados.md), [README](../README.md) | Testes, infraestrutura e builds disponíveis. Validação final em aparelho básico pendente. |
| Documentação e planejamento | Artefatos técnicos e de planejamento da avaliação | [#31](https://github.com/OldDeux/QueimadaZero/issues/31), [#33](https://github.com/OldDeux/QueimadaZero/issues/33), [#67](https://github.com/OldDeux/QueimadaZero/issues/67) | [README](../README.md), [CHANGELOG](../CHANGELOG.md) | Documentação existente em revisão. Diagramas de casos de uso, EAP, plano de sprints e registro de IA precisam de consolidação. |

## 12. Base para a EAP

O escopo pode ser decomposto em **planejamento e descoberta** (estudo de caso, personas e requisitos), **design e experiência** (protótipos, acessibilidade e navegação), **arquitetura e infraestrutura** (Flutter, CI, Docker e Firebase), **funcionalidades** (módulos da seção 4), **integrações e persistência** (fontes públicas, cache, Firestore e FCM), **testes e validação** (critérios da seção 10) e **documentação e entrega acadêmica** (artefatos da seção 7). A tabela de rastreabilidade fornece as referências para definir os pacotes e suas dependências.
