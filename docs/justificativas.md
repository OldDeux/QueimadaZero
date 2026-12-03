# Justificativas — QueimadaZero

Aqui explicamos as principais decisões que tomamos nos protótipos da Atividade 04. A ideia é mostrar o motivo de cada escolha, ligando com o que já tínhamos definido no estudo de caso, na pesquisa, nas personas e nos requisitos.

Protótipos:

- Baixa fidelidade: `docs/prototipoBaixaFidelidade.pdf`
- Alta fidelidade: `docs/prototipoAltaFidelidade.pdf`
- Figma: https://www.figma.com/design/1kL4d8dQ6QXWHTPWTpt4ln

---

## 1. Cores

A paleta já tinha sido definida no estudo de caso: **laranja, vermelho e preto**. São cores que passam a ideia de alerta, e isso combina com o assunto do app.

| Cor | Código | Onde usamos |
|---|---|---|
| Laranja | `#F05A28` | Logo, ícones e destaques |
| Laranja escuro | `#C2410C` | Botões principais, como "Estou vendo fumaça" |
| Vermelho | `#D92D20` | Risco crítico, alertas e o botão de excluir |
| Preto | `#141414` | Textos e botões secundários |
| Cinza | `#5C5C5C` | Textos de apoio (horário, fonte, legenda) |
| Verde | `#2F7D59` | Só para "deu certo" e para ar de boa qualidade |

Alguns cuidados que tivemos:

- **Laranja mais escuro nos botões.** O laranja normal com texto branco fica com pouco contraste. Por isso usamos um tom mais escuro nos botões, para o texto ficar fácil de ler.
- **Verde só em casos específicos.** Ele aparece só quando precisa passar a ideia de "tudo certo". Em qualquer outro lugar, fugiria da paleta e poderia confundir com a escala de risco.
- **Mapa de calor em laranja → vermelho.** Quanto mais vermelho, maior a concentração de focos.

No protótipo que o grupo tinha feito antes, a cor principal era um azul petrolado. Voltamos para a paleta do estudo de caso para manter a coerência com o que já estava definido.

## 2. Tipografia

Usamos a fonte **Manrope** em todo o app. Ela é sem serifa, tem letras bem abertas e continua legível em tamanhos pequenos, o que ajuda quem está usando o celular no sol.

| Uso | Tamanho | Peso |
|---|---|---|
| Títulos | 24px | ExtraBold |
| Subtítulos | 18px | Bold |
| Texto normal | 15px | Regular |
| Legendas | 12px | Medium |

A hierarquia é simples: primeiro vem o que importa (o nível de risco, a distância), em letra grande e forte. Depois vêm os detalhes, menores e em cinza. Evitamos textos muito pequenos: o mínimo é 12px, e só algumas etiquetas bem curtas, como "RECOMENDADO", ficaram com 11px.

## 3. Organização das informações

A persona prioritária, a Ana Maria, precisa de três respostas: **tem risco perto de mim, onde ele está e o que eu faço agora**. Organizamos as telas seguindo essa ordem.

- **Mapa (tela inicial):** logo no topo aparece o card "Risco na sua região", com o nível e a distância do foco mais perto. O mapa vem logo abaixo, e as orientações ficam a um toque de distância.
- **Alerta:** a informação principal fica num card vermelho grande (distância, risco e horário). Logo embaixo vem uma dica rápida ("feche portas e janelas") e os botões "Ver no mapa" e "Como me proteger".
- **Distância em km, e não coordenada.** Na pesquisa vimos que "foco a 3,2 km" é muito mais fácil de entender do que uma coordenada.
- **Sempre mostramos a hora da atualização e a fonte** ("INPE + relatos"), para a pessoa saber se a informação é recente.

## 4. Navegação

- **Menu fixo embaixo com 4 abas:** Mapa, Meus relatos, Qualidade do ar e Orientações. São as funções principais. O menu embaixo fica ao alcance do polegar, o que ajuda quem está usando com uma mão só.
- **Botão "Estou vendo fumaça" grande, na tela inicial.** O relato precisa ser feito em poucos passos, então o botão ocupa a largura toda para ser fácil de achar e de tocar.
- **Sino e configurações no topo.** O sino leva aos alertas, e o ícone de ajustes leva às configurações de localização e alertas.
- **Entrada só com o nome.** No começo a ideia era não ter login, porque no estudo de caso vimos que, se o relato exigir cadastro, a pessoa desiste. Mas a professora pediu que o app tenha pelo menos o nome de quem usa, para ficar registrado. Então a primeira tela pede só o nome, sem senha e sem e-mail, e ele fica salvo no próprio celular. O relato continua anônimo: o nome nunca vai junto. Canais oficiais, como o app Guardiões da Amazônia e a Linha Verde do IBAMA, também aceitam denúncia de queimada sem identificação. Para trocar de nome, é só sair nas configurações e entrar de novo.

O fluxo principal ficou assim:

**Mapa → Estou vendo fumaça → foto, localização e descrição → Relato enviado → Meus relatos → Detalhe do relato**

## 5. Componentes

| Componente | Para que serve |
|---|---|
| Card de risco | Mostra o nível de risco e a distância logo na primeira tela |
| Marcador de foco com etiqueta | Mostra o foco no mapa com o nível escrito embaixo (Moderado, Alto, Crítico) |
| Botões grandes | Fáceis de tocar com pressa ou com uma mão só |
| Painel do foco (abre de baixo para cima) | Mostra o detalhe do foco sem sair do mapa |
| Etiquetas de status | Enviado, Confirmado e Não confirmado, cada um com ícone e texto |
| Chaves liga/desliga | Nas configurações de localização, alertas, som e vibração |
| Faixa "sem internet" | Avisa que os dados são os salvos no celular e de que horas eles são |
| Janela de confirmação | Pergunta antes de excluir um relato, porque não dá para desfazer |

**Sobre os status no protótipo:** o grupo propôs os estados **Enviado**, **Confirmado** e **Não confirmado**. A ideia era usar a coincidência com focos do INPE ou com relatos próximos, sem uma equipe de análise manual. O fluxo entregue mostra os itens na fila e os retira quando o servidor confirma a gravação. Essa confirmação técnica ainda não cria os status de análise do protótipo.

## 6. Acessibilidade

- **A cor nunca é a única informação.** Os focos têm o nível escrito na etiqueta, a legenda do mapa de calor tem texto (Baixo, Moderado, Alto, Crítico) e os status têm ícone e nome. Isso ajuda quem tem daltonismo.
- **Bom contraste.** Os textos principais são pretos em fundo claro, e o cinza dos textos de apoio é escuro o bastante para ler no sol.
- **Áreas de toque grandes.** Os botões principais são altos e largos, pensando em quem está com pressa ou tem dificuldade motora.
- **Alerta por mais de um canal.** O alerta aparece na tela, toca som e vibra. Assim chega a quem não está olhando o celular ou não ouve o som.
- **Textos curtos e diretos**, pensando em quem está com pressa ou não tem costume com tecnologia.

Para quando o app for desenvolvido, ficam dois pontos: respeitar o tamanho de fonte que a pessoa escolhe no celular e colocar descrição nos ícones para o leitor de tela.

## 7. Contexto de uso

O app vai ser usado em situações bem diferentes. A Ana usa em casa ou no trabalho. O Joaquim, brigadista, usa em campo, no sol, com fumaça e sinal fraco. Por isso:

- **Sol forte:** alto contraste e letras em negrito nas informações principais.
- **Pressa e uma mão só:** botões grandes e menu embaixo. No formulário atual, a foto e a confirmação da posição são obrigatórias, e a descrição é opcional.
- **Sinal fraco ou sem internet:** o mapa mostra os dados salvos, com a hora da última atualização. Um relato feito sem internet é enviado quando a conexão volta.
- **App fechado:** o protótipo prevê notificação com o celular bloqueado. A entrega atual gera alertas locais enquanto o app está em uso. O envio regional continua pendente.
- **Celular simples:** evitamos animações pesadas e mapas 3D.
- **Privacidade:** o app explica para que usa a localização antes de pedir, deixa desligar nas configurações e não mostra o nome de quem enviou o relato.

## 8. Arquitetura do sistema

O aplicativo usa Flutter e Dart, com Android como plataforma prioritária e build Web de apoio. A Clean Architecture organiza domínio, dados e apresentação por funcionalidade. O Riverpod conecta fontes, repositórios, casos de uso e telas. Nos testes, os providers permitem substituir as dependências. [Arquitetura](arquitetura.md)

### Armazenamento e plano Spark

A equipe adotou bytes no campo `denuncias.foto` para manter o Spark sem depender de um bucket do Firebase Storage. O app aplica a orientação da imagem, remove EXIF, converte para JPEG e reduz qualidade e dimensões até 500 KiB. O formulário exige foto. As regras aceitam o campo ausente e, quando presente, conferem seu tipo, tamanho e SHA-256. O índice do campo foi desabilitado, e o cliente não tem permissão de leitura da denúncia. [Foto](foto-relato.md) · [Modelagem](modelagem-firestore.md) · [Índices](../firestore.indexes.json) · [Regras](../firestore.rules) · [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59)

### Identificação local, sessão anônima e Meus relatos

A entrada do PR #64 pede nome, sem senha nem e-mail, e o guarda no dispositivo. O PR #75 liga a fila ao Firebase Auth e usa uma sessão anônima para atender às regras de gravação. O lote cria uma denúncia privada e uma ocorrência consultável com o mesmo hash. Nome e UID ficam fora dos dois documentos. A posição enviada corresponde à observação confirmada pela pessoa.

Meus relatos mostra a fila e o histórico local de envios. Quando o servidor confirma a gravação, o app guarda o identificador e o horário no dispositivo e retira o item da fila. A lista usa esse registro local, sem associar relatos ao perfil pelo Firebase. O detalhe do relato e a confirmação pelo agrupamento ainda faltam. [Navegação](navegacao.md) · [Fila](fila-relatos.md) · [PR #64](https://github.com/OldDeux/QueimadaZero/pull/64) · [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75)

### Processamento no aplicativo e FCM

O app consulta diretamente o INPE e a Open-Meteo, calcula proximidade e prioridade, estima fumaça com o vento salvo e gerencia a fila local. A equipe manteve o Spark e não usa Cloud Functions, cujo deploy exige Blaze. O algoritmo de agrupamento existe e usa a fonte demonstrativa. A consulta por área das ocorrências do Firestore ainda precisa ser ligada. O SDK nativo de FCM está na configuração Android; tópicos regionais, renovação de tokens e a infraestrutura que publica alertas com o app fechado seguem pendentes. [Planos do Firebase](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans) · [Agrupamento](agrupamento-relatos.md) · [#22](https://github.com/OldDeux/QueimadaZero/issues/22)

### Cache de mapa e dados ambientais

O app guarda os tiles raster do OpenStreetMap já exibidos. O servidor público veda a busca antecipada em massa. O cache segue os cabeçalhos do servidor e revalida os trechos vencidos quando possível. Sem rede, um trecho nunca visto fica indisponível. A última busca de focos fica salva separadamente e exibe o horário dos dados. O download antecipado de região inteira exigiria outra fonte que autorize essa operação. [Mapa offline](mapa-offline.md) · [Política dos tiles do OpenStreetMap](https://operations.osmfoundation.org/policies/tiles/)

A Open-Meteo fornece vento e US AQI. O PR #74 completou a aba do ar, a atualização a cada cinco minutos e a ligação do AQI à prioridade. O último dado próximo pode ser usado como reserva. A fila persiste no dispositivo e envia quando há conexão e uma tentativa ocorre. O app desativa a persistência nativa do Firestore para evitar uma segunda fila. [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) · [Envio anônimo](envio-anonimo.md)

### Gerência de estado: Riverpod

A equipe escolheu Riverpod em vez de Bloc porque os fluxos do QueimadaZero podiam compartilhar fontes, repositórios e casos de uso por providers, com menos classes de coordenação do que a estrutura com eventos e estados avaliada para o projeto. A escolha também facilita expressar dependências entre a consulta ambiental, a posição do GPS e a fila. Os testes podem substituir fontes por `overrideWithValue`, e as telas que usam `AsyncValueView` compartilham a apresentação de carregamento, falha e nova tentativa. [Arquitetura](arquitetura.md)

## 9. Do baixa para o alta fidelidade

Algumas coisas mudaram entre as duas versões depois que conferimos o protótipo com os requisitos:

- **O relato era em 3 telas** (foto, local e envio, como estava no estudo de caso) **e virou uma tela só**, com os 3 passos numerados. Ficou mais rápido e a pessoa vê tudo antes de enviar.
- **Entraram telas que faltavam:** permissão de localização, notificação com o celular bloqueado, mapa sem internet, configurações e confirmação antes de excluir um relato.
- **Os focos ganharam etiqueta com o nível escrito**, para não depender só da cor.

## 10. Validação na Unidade II

A navegação atual usa quatro abas, confirma o GPS no formulário e abre Meus relatos depois do registro local. O protótipo também previa confirmação com protocolo, detalhe completo do enviado e notificação na tela bloqueada. Essas diferenças estão detalhadas na [navegação](navegacao.md) e no [escopo](escopo.md).
