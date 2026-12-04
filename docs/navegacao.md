# Navegação do aplicativo — QueimadaZero

O aplicativo abre na Home depois de carregar a identificação local. As quatro abas concentram o mapa, os relatos, a qualidade do ar e as orientações. Relato, alertas, configurações, permissão de localização e detalhe de alerta abrem fora do menu inferior.

A referência funcional é a [main em `e68f075`](https://github.com/OldDeux/QueimadaZero/tree/e68f0753b3648aee7a6f90ba4fb67ecc7f58c244), consultada em 02/12/2026. O [PR #76](https://github.com/OldDeux/QueimadaZero/pull/76) complementa essa base com o histórico local de enviados. Os PRs [#73 — histórico de alertas](https://github.com/OldDeux/QueimadaZero/pull/73), [#74 — aba de qualidade do ar](https://github.com/OldDeux/QueimadaZero/pull/74) e [#75 — envio anônimo](https://github.com/OldDeux/QueimadaZero/pull/75) fazem parte desta referência.

## Inventário de telas e componentes

### Rotas registradas

| Rota | Tela e classe | Acesso e função | Destinos e estado |
| --- | --- | --- | --- |
| `/entrar` | Entrada · [`EntrarPage`](../app/lib/features/usuario/presentation/pages/entrar_page.dart) | Redirecionamento quando o aparelho está sem nome salvo. Solicita e valida o nome. | **Entrar** salva o perfil e o roteador abre a Home. Implementada na [#9](https://github.com/OldDeux/QueimadaZero/issues/9). |
| `/mapa` | Home, aba **Mapa** · [`MapaPage`](../app/lib/features/focos/presentation/pages/mapa_page.dart) | Rota inicial. Mostra o card de AQI e alterna mapa e lista de focos. Também é acessada pela aba e por **Ver no mapa** no alerta. | Abre relato, alertas, configurações, explicação de localização quando oferecida e painel de foco no mapa. Implementada. |
| `/relatos` | Aba **Meus relatos** · [`MeusRelatosPage`](../app/lib/features/denuncia/presentation/pages/meus_relatos_page.dart) | Pelo menu inferior ou pelo encerramento do formulário após salvar ou detectar duplicidade. Mostra a fila, o histórico local de enviados com filtros e status (Enviado, Confirmado, Não confirmado, #82) e a ação manual de tentar enviar. | Troca de aba, alertas e configurações. Envio real na `main` pelo #75. O histórico local entrou pelo PR #76. O detalhe do relato continua pendente na [#14](https://github.com/OldDeux/QueimadaZero/issues/14). |
| `/qualidade-ar` | Aba **Qualidade do ar** · [`QualidadeArPage` na main](https://github.com/OldDeux/QueimadaZero/blob/e68f0753b3648aee7a6f90ba4fb67ecc7f58c244/app/lib/features/qualidade_ar/presentation/pages/qualidade_ar_page.dart) | Menu inferior. Na `main`, apresenta índice, PM2,5, horário, escala, cuidados e atualização a cada cinco minutos ou sob demanda. | Orientações, alertas, configurações e demais abas. |
| `/dicas` | Aba **Orientações** · [`DicasPage`](../app/lib/features/dicas/presentation/pages/dicas_page.dart) | Menu inferior, **Como me proteger** no alerta ou, na `main`, atalho na aba de qualidade do ar. Consulta dicas de proteção, inclusive para grupos de risco. | Demais abas, alertas e configurações. Conteúdo local implementado na [#13](https://github.com/OldDeux/QueimadaZero/issues/13). |
| `/relatar` | **Estou vendo fumaça** · [`RelatarPage`](../app/lib/features/denuncia/presentation/pages/relatar_page.dart) | Botão principal da Home. Abre formulário com foto, localização e descrição opcional. | Câmera/galeria do sistema, explicação de localização e retorno pelo botão Voltar. Relato novo abre a confirmação; relato repetido volta para Meus relatos. Formulário implementado. |
| `/relato-enviado` | **Relato enviado** · [`RelatoEnviadoPage`](../app/lib/features/denuncia/presentation/pages/relato_enviado_page.dart) | Aberta depois de enviar um relato novo. Mostra o protocolo e acompanha a fila: enviando, enviado ou guardado esperando internet. | **Acompanhar relato** abre Meus relatos. **Voltar ao mapa** e o voltar do celular abrem a Home, porque a confirmação substitui o formulário. Implementada na [#81](https://github.com/OldDeux/QueimadaZero/issues/81). |
| `/alertas` | **Alertas** · [`AlertasPage` na main](https://github.com/OldDeux/QueimadaZero/blob/e68f0753b3648aee7a6f90ba4fb67ecc7f58c244/app/lib/features/alertas/presentation/pages/alertas_page.dart) | Sino no topo das quatro abas. Na `main`, consulta os alertas locais e indica quais já foram vistos. | Tocar num item abre o detalhe. Voltar restaura a tela anterior. |
| `/configuracoes` | **Configurações** · [`ConfiguracoesPage`](../app/lib/features/configuracoes/presentation/pages/configuracoes_page.dart) | Ícone de ajustes no topo das abas. Controla localização, som e vibração e mostra o nome local. | Ligar localização abre a explicação. Desligar atua na própria tela. **Sair** volta para Entrada. Voltar retorna à tela anterior. Implementada. |
| `/permissao-localizacao` | Explicação de localização · [`PermissaoLocalizacaoPage`](../app/lib/features/localizacao/presentation/pages/permissao_localizacao_page.dart) | Ação de ativar no mapa/lista, no relato ou em Configurações. Explica a finalidade antes do pedido do sistema. | Concessão retorna `true` à origem. **Agora não** retorna `false`. Recusa ou falha mostra orientação para tentar novamente. Em dispositivo nativo, bloqueio permanente ou GPS desligado pode oferecer os ajustes do celular. Implementada. |
| `/alerta/:focoId` | **Alerta de proximidade** · [`AlertaProximidadePage`](../app/lib/features/alertas/presentation/pages/alerta_proximidade_page.dart) | Aberta pelo [`OuvinteAlertas`](../app/lib/features/alertas/presentation/widgets/ouvinte_alertas.dart) quando o monitor gera um alerta local. Na `main`, também abre por um item de Alertas. | **Ver no mapa**, **Como me proteger**, **Marcar como visto**, alertas anteriores ou Voltar. Detalhe implementado. Push com o app fechado segue na [#22](https://github.com/OldDeux/QueimadaZero/issues/22). |

### Componentes sem rota própria

| Componente | Acesso e comportamento |
| --- | --- |
| [`AppShell`](../app/lib/core/presentation/app_shell.dart) | Menu inferior com quatro abas. O `StatefulShellRoute.indexedStack` conserva o estado de cada aba, e tocar novamente na aba atual volta ao início dela. |
| [`AcoesTopo`](../app/lib/core/presentation/acoes_topo.dart) | Sino e ajustes fazem `context.push` para as telas correspondentes. |
| [`CardQualidadeAr`](../app/lib/features/qualidade_ar/presentation/widgets/card_qualidade_ar.dart) | Resumo dentro da Home. Exibe dados ou ação de tentar novamente. A aba de qualidade do ar é acessada pelo menu inferior. |
| [`FocosMapa` e `FocosProximos`](../app/lib/features/focos/presentation/widgets) | Alternância **Mapa/Lista** na Home, sem troca de rota. A lista mostra os dados diretamente. O toque num marcador abre um painel inferior modal com os detalhes. O código inclui painel de grupo de fumaça quando existe grupo disponível. A leitura colaborativa por área ainda está pendente. |
| [`ImagePickerCameraDataSource`](../app/lib/features/denuncia/data/datasources/camera_datasource.dart) | **Tirar foto** e **Escolher da galeria** abrem a interface da plataforma via `image_picker`. Cancelar retorna ao formulário e preserva a foto anterior. O app mostra um erro se a captura ou o tratamento falhar. |
| Confirmação de GPS e aviso de registro | A confirmação ocorre dentro de `RelatarPage`. O aviso de relato salvo ou duplicado é um `SnackBar`. A fila segue em `/relatos`; não há página separada de protocolo. |

## Fluxo principal

O [roteador GoRouter](../app/lib/core/router/app_router.dart) inicia em `Rotas.mapa`. O [app](../app/lib/app.dart) mostra apenas o fundo enquanto lê o nome salvo. Depois aplica o redirecionamento para Entrada, se necessário. As [constantes de rota](../app/lib/core/router/rotas.dart) centralizam os caminhos. As páginas secundárias entram na pilha por `push`, e ações que selecionam um destino nas abas usam `go`.

```mermaid
flowchart TD
    Inicio(["Abrir o aplicativo"]) --> Fundo["Ler identificação local"]
    Fundo --> Perfil{"Existe nome salvo?"}
    Perfil -->|Não| Entrar["Entrada /entrar"]
    Perfil -->|Sim| Home
    Entrar -->|Entrar| Home

    subgraph Menu["Menu inferior · quatro abas"]
        direction LR
        Home["Mapa e Home /mapa"]
        Relatos["Meus relatos /relatos"]
        Ar["Qualidade do ar /qualidade-ar"]
        Dicas["Orientações /dicas"]
    end

    Navegacao(["Selecionar no menu inferior"]) --> Home & Relatos & Ar & Dicas
    Home -->|Estou vendo fumaça| Form["Relato /relatar"]
    Form -->|Retorno sem enfileirar| Home
    Form -->|Salvar ou detectar duplicidade| Relatos
    Home -->|Tocar no marcador| Modal[["Painel de detalhes do foco"]]
    Modal -->|Fechar| Home

    Topo(["Sino e ajustes nas abas"]) -->|Sino| Alertas["Alertas /alertas"]
    Topo -->|Ajustes| Config["Configurações /configuracoes"]
    Alertas -->|Tocar no alerta · PR 73| Detalhe["Alerta de proximidade /alerta/:focoId"]
    Monitor(["Monitor local do app"]) -.->|Alerta novo| Detalhe
    Detalhe -->|Ver no mapa| Home
    Detalhe -->|Como me proteger| Dicas
    Ar -->|Atalho de orientações · PR 74| Dicas
    Config -->|Sair| Entrar
    Config & Home & Form -->|Ativar localização quando oferecido| Perm["Explicação /permissao-localizacao"]
    Perm -->|Permitir| Sistema[["Pedido de permissão do sistema"]]
    Sistema -->|Concessão| Origem(["Tela que pediu a localização"])
    Sistema -->|Recusa ou falha| Perm
    Perm -->|Agora não| Origem
    Alertas & Config & Detalhe -->|Voltar quando há pilha| Anterior(["Tela anterior"])
```

No detalhe do alerta, **Ver no mapa** abre a Home sem selecionar automaticamente o marcador daquele foco. **Marcar como visto** atualiza o histórico e volta à tela anterior quando possível, ou vai para a Home. Tocar num alerta anterior dentro do próprio detalhe substitui o detalhe atual por outro.

## Fluxo do relato de fumaça

O formulário reúne foto, localização e descrição opcional de até 200 caracteres. Foto e localização podem ser resolvidas em qualquer ordem. O botão **Enviar relato** fica disponível com foto pronta, posição confirmada e ainda válida, rastreamento ligado e nenhuma captura ou gravação em andamento. A descrição não é obrigatória.

No diagrama, nós arredondados indicam telas ou destinos, losangos indicam decisões, e caixas com borda dupla indicam etapas internas ou interfaces do sistema. O caminho de envio real corresponde à `main` com o PR #75.

```mermaid
flowchart TD
    Home(["Home /mapa"]) -->|Estou vendo fumaça| Form(["Formulário /relatar"])
    Form -->|Tirar foto ou escolher da galeria| Seletor[["Câmera ou galeria do sistema"]]
    Seletor --> Foto{"Imagem selecionada?"}
    Foto -->|Cancelou| Form
    Foto -->|Acesso falhou| ErroFoto["Exibir falha de acesso"]
    Foto -->|Sim| Trata[["Processar JPEG e remover EXIF"]]
    Trata --> Valida{"Imagem tratada?"}
    Valida -->|Não| ErroFoto
    Valida -->|Sim| Form
    ErroFoto --> Form

    Form -->|Conferir posição| GPS{"GPS autorizado e com posição válida?"}
    GPS -->|Não| Perm(["Ativar localização ou tentar obter a posição novamente"])
    Perm -->|Voltar da permissão ou repetir busca| Form
    GPS -->|Sim| Confirma["Tocar em Confirmar localização"]
    Confirma --> Form
    Form -->|Descrição opcional| Form
    Form -->|Voltar antes de salvar| Home
    Form -->|Enviar com foto e posição confirmada| Local[["Calcular hash, checar duplicidade e enfileirar"]]
    Local --> Resultado{"Resultado do registro local"}
    Resultado -->|Falha| Erro["Mostrar erro no formulário"]
    Erro --> Form
    Resultado -->|Salvo ou já registrado| Fila(["Aviso e Meus relatos /relatos"])
    Fila -.->|Tentativa imediata, periódica, manual ou reconexão| Rede{"Conexão disponível?"}
    Rede -->|Não| Aguarda[["Manter o item na fila"]]
    Rede -->|Sim · envio na main| Envio[["Sessão anônima e gravação em lote"]]
    Envio --> Confirmado{"Servidor confirmou o relato?"}
    Confirmado -->|Sim, inclusive reenvio confirmado| Remove[["Registrar envio e retirar da fila"]]
    Confirmado -->|Falha de rede ou servidor| Aguarda
    Aguarda -.->|Nova tentativa com rede| Rede
    Remove --> Fila
```

- **Foto.** Câmera e galeria dependem dos recursos e permissões da plataforma. O aplicativo converte erros de acesso em falha do formulário. O tratamento interno gera a foto preparada, comprimida e sem EXIF. A captura cancelada retorna normalmente. [Foto do relato](foto-relato.md)
- **GPS.** A pessoa vê coordenadas e precisão aproximada e confirma a leitura exibida. Uma leitura nova do GPS não substitui a posição confirmada. Atualizar a localização, perder uma posição válida ou desligar o rastreamento invalida a confirmação. [Localização](localizacao.md)
- **Registro e retorno.** Se gravar na fila falhar, o formulário permanece aberto com o erro. Quando guarda o relato, informa que ele foi salvo e vai para Meus relatos. Quando o mesmo hash já está na fila ou no registro local de envios, exibe o aviso correspondente e também vai para Meus relatos. O aviso de salvamento se refere ao dispositivo. [Fila offline](fila-relatos.md)
- **Sincronização.** Na `main`, o envio em segundo plano da interface acontece enquanto o app observa a fila, com nova tentativa ao reconectar, a cada dois minutos enquanto o enviador está ativo ou pelo botão de tentativa manual. Ausência de rede e recusa sem confirmação mantêm o item na fila. Se uma recusa indicar possível repetição, o repositório pode confirmar a existência da ocorrência pelo ID e registrar o envio. O modo de demonstração simula o envio. [Implementação do envio na main](envio-anonimo.md)

## Fluxos complementares e evidências de experiência

| Aspecto | Verificação no fluxo | Situação |
| --- | --- | --- |
| Abas e atalhos | Quatro abas no menu inferior. Da Home, o formulário, a aba de AQI, Orientações, o sino e os ajustes são acessíveis com um toque cada. | **Atendido no fluxo.** As páginas secundárias e o painel modal ficam fora da contagem de abas. |
| Detalhes do foco | Na visualização Mapa, tocar num marcador abre o painel de detalhes. Na Lista, dados são apresentados nos próprios cartões. | **Atendido no fluxo.** Não há rota independente de foco. |
| Registro em poucos passos | Com GPS já autorizado e posição disponível, o caminho exige ao menos abrir o formulário, acionar câmera/galeria, confirmar a localização e tocar em Enviar. Há ainda ações no seletor da plataforma e eventuais pedidos de permissão. | **Parcial.** O acesso é direto, mas o fluxo básico já tem quatro ações no app, acima da meta de até três interações do estudo de caso. |
| Alerta em dois toques | Na `main`, sino → item do histórico abre o detalhe, se houver item. Tocar em **Ver no mapa** a partir dali acrescenta uma ação. O monitor também pode abrir o detalhe automaticamente quando o app está em uso. | **Atendido para abrir o detalhe local na main.** O fluxo pela notificação com o app fechado depende da #22. |
| Qualidade do ar | Na `main`, Home e aba compartilham dados. A aba permite puxar para atualizar e abrir Orientações. Quando falta GPS usa Aracaju. Quando uma busca falha, pode mostrar a última medição válida em cache, com horário, ou o estado de falha. | **Implementado na main.** |
| Retorno e permissões | Telas empilhadas retornam à origem. O formulário bem-sucedido troca para Meus relatos. Recusa de GPS mantém o rastreamento desligado e permite tentar de novo. | **Atendido na inspeção.** Os caminhos usam retornos diferentes de acordo com a ação. |
| Uso offline e feedback | As orientações são locais. Trechos já vistos do mapa e focos salvos podem ser consultados sem rede. A fila persiste o relato e sinaliza se está aguardando ou enviando. O AQI tem cache de reserva. | **Parcial.** O download de região inteira segue indisponível. O histórico de enviados é local. |
| Legibilidade e acessibilidade | Tema claro de alto contraste, rótulos de risco, alternativa em lista e botões com textos. O projeto contém testes de contraste, navegação e formulário em largura reduzida. | **Há evidência no código e nos testes versionados.** Uso sob sol, leitor de tela e ergonomia num aparelho básico precisam de validação prática. |

O [tema](../app/lib/core/theme/app_theme.dart) e a [paleta](../app/lib/core/theme/app_colors.dart) dão suporte à leitura em modo claro. A família Manrope é empacotada com o app e fica disponível offline. Os testes documentados incluem contraste e altura dos botões. [Testes de tema](../app/test/core/theme) · [Testes de navegação](../app/test/core/router/navegacao_test.dart) · [Testes do formulário](../app/test/features/denuncia/presentation/relatar_page_test.dart) · [Licença da fonte](../app/assets/fonts/OFL.txt)

## Perfil local, Auth e histórico

**Entrada** guarda apenas o nome validado no dispositivo. O estado desse perfil controla o redirecionamento do roteador. Em Configurações, **Sair** remove o nome e volta para Entrada; os dados locais da fila e as preferências ficam no dispositivo.

Na `main`, o Firebase Auth é acionado pelo adaptador quando o envio precisa de sessão anônima, fora do fluxo de telas. O nome local e o UID da sessão ficam fora dos documentos. A fila registra sucesso localmente e retira o item confirmado. Meus relatos mostra a fila e os envios registrados no aparelho, com identificador e horário. Consulta remota de enviados por perfil e detalhe de denúncia continuam fora do fluxo. [Modelagem do Firestore](modelagem-firestore.md)

## Comparação com os protótipos da Unidade I

A comparação utiliza as pranchas dos protótipos e as decisões registradas pelo grupo. As diferenças abaixo são de navegação ou de estado da entrega. [Baixa fidelidade](prototipoBaixaFidelidade.pdf) · [Alta fidelidade](prototipoAltaFidelidade.pdf) · [Justificativas](justificativas.md)

| Funcionalidade | Fluxo planejado | Fluxo implementado e diferença | Justificativa registrada |
| --- | --- | --- | --- |
| Entrada e Home | Abertura seguida da Home de monitoramento, com destaque para o risco na região. | Nome local antes da Home no primeiro acesso. A Home dá destaque ao card de AQI acima da área de focos. | A entrada com nome foi registrada a pedido da professora. O card de AQI é entrega da Unidade II. [#9](https://github.com/OldDeux/QueimadaZero/issues/9) · [#10](https://github.com/OldDeux/QueimadaZero/issues/10) |
| Mapa e detalhe | Mapa, visualização de calor e painel inferior do foco. | O painel segue dentro da Home, e o seletor alterna mapa e lista na mesma aba. | O código da Home registra a lista como alternativa acessível para consulta dos focos. |
| Formulário de denúncia | Baixa fidelidade distribui foto, localização e descrição em passos. Alta fidelidade inclui confirmação de envio com protocolo e ação para acompanhar. | Uma página reúne os campos e exige foto e confirmação de GPS. Ao salvar, aparece um aviso e abre Meus relatos com o item na fila. | O comportamento atual segue a confirmação do [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71) e a persistência da fila offline. |
| Histórico e detalhe do relato | Acompanhamento de relatos, status e tela de detalhes no protótipo. | Meus relatos mostra a fila e a lista dos envios registrados no aparelho. O detalhe e a exclusão de um relato enviado ainda não têm rota ou ação. | O histórico local usa apenas identificador e horário. [PR #76](https://github.com/OldDeux/QueimadaZero/pull/76) |
| Alertas | Notificação na tela bloqueada, detalhe de proximidade e histórico. | Na `main`, histórico local e detalhe acessível pelo sino ou gerado pelo monitor do app. Não há transição por notificação push na tela bloqueada. | FCM regional e recebimento em segundo plano estão na [#22](https://github.com/OldDeux/QueimadaZero/issues/22). |
| Qualidade do ar e orientações | Abas próprias de qualidade do ar e proteção respiratória. | Menu mantém as duas abas. Na `main`, a aba AQI usa Open-Meteo e oferece atalho para Orientações. | A implementação usa o US AQI e mapeia os números para os cinco níveis de interface. [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) |

## Roteiro para a demonstração

Use a versão da `main` referenciada neste documento para demonstrar rotas e integrações dos PRs #73–#75.

1. Abre o app sem nome salvo, preenche a entrada e mostra a Home com as quatro abas.
2. Abre **Mapa/Lista**, toca num foco e fecha o painel. Consulta **Qualidade do ar**, mostra o horário e o atalho para Orientações.
3. Abre **Estou vendo fumaça**, usa uma imagem de teste e confirma a posição exibida. Com o GPS ainda disponível, desativa a conexão, registra o relato e mostra **Esperando envio** em Meus relatos.
4. Na `main` com Firebase configurado, restabelece a conexão e observa a retirada do item após confirmação. Na demonstração em modo simulado, explica que o envio é fictício. Confira também a seção Relatos enviados, que usa o registro local do aparelho.
5. Abre o histórico pelo sino. Se houver um alerta local registrado no aparelho, abre o detalhe e mostra **Ver no mapa** e **Como me proteger**. Caso contrário, demonstra o estado vazio.
6. Em Configurações, mostra o controle de localização, som e vibração e encerra o perfil local para voltar à Entrada.

Capturas úteis de uma execução real: **Entrada**, **Home com AQI e mapa**, **painel de foco**, **aba de qualidade do ar**, **formulário com posição confirmada**, **fila offline**, **histórico e detalhe do alerta**, **configurações de localização** e **orientações**. Para capturas acadêmicas, use uma imagem de teste e evite expor nome ou coordenadas pessoais.

## Rastreabilidade

| Fluxo | Referência funcional e de público | Evidência |
| --- | --- | --- |
| Home, mapa e consulta de focos | RF01–RF04, RF13–RF15. Ana Maria consulta o risco próximo; Joaquim consulta focos em campo. | [#11](https://github.com/OldDeux/QueimadaZero/issues/11) · [PR #54](https://github.com/OldDeux/QueimadaZero/pull/54) · [Mapa offline](mapa-offline.md) |
| Entrada e localização | Tela de entrada da avaliação, RF05 e RNF04. As duas personas precisam controlar quando o GPS é usado. | [PR #64](https://github.com/OldDeux/QueimadaZero/pull/64) · [Localização](localizacao.md) |
| Fumaça e histórico próprio | RF06–RF09 e RNF07–RNF09. Joaquim precisa registrar em campo; Ana pode colaborar ao ver fumaça. | [#12](https://github.com/OldDeux/QueimadaZero/issues/12) · [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71) · [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75) |
| Alertas, qualidade do ar e proteção | RF10–RF12. Ana precisa interpretar o risco e chegar rapidamente às orientações. | [PR #73](https://github.com/OldDeux/QueimadaZero/pull/73) · [PR #74](https://github.com/OldDeux/QueimadaZero/pull/74) · [Orientações](../app/lib/features/dicas/presentation/pages/dicas_page.dart) |

Os códigos RF/RNF estão em [Requisitos](requisitos.md), e os perfis em [Personas](personas.md). O [Escopo](escopo.md) reúne limites e critérios de aceitação. A [Arquitetura](arquitetura.md) posiciona o roteamento na apresentação e mantém fila, GPS e integrações por trás dos casos de uso. O [Diagrama de casos de uso](diagrama-de-casos-de-uso.md) relaciona os atores aos fluxos descritos aqui.
