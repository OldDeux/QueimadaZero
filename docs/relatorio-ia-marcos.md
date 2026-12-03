# Relatório de utilização de Inteligência Artificial — QueimadaZero

**Ferramenta utilizada:** Claude Code (Anthropic), no aplicativo desktop  
**Modelo:** Claude Opus 5.5  
**Etapa:** Unidade II

## Utilização da IA

O Claude Code foi utilizado como ferramenta de apoio técnico no desenvolvimento das minhas tarefas no QueimadaZero. Ele trabalhou direto no repositório: lia o código, implementava as funcionalidades, escrevia os testes, rodava a validação no Docker (format, analyze e testes) e conferia as telas no navegador, na largura de um celular (375 px). Também ajudou na organização do GitHub: branches, commits, Pull Requests, labels, milestone e Kanban.

As principais tarefas desenvolvidas com auxílio da IA foram:

- **Base do projeto (#6, #7, #15, #33, #34, #36):** Clean Architecture por feature, Riverpod, navegação e tema de alto contraste, ambiente Flutter com Docker, CI no GitHub Actions e o planejamento da Unidade II.
- **Localização e alertas (#20, #21):** geolocalização em tempo real com opção de desligar, cálculo de distância e alerta de proximidade com som e vibração, sem repetir o alerta do mesmo foco.
- **Focos do INPE (#16):** consumo da API com timeout, tratamento de erro 500 e falta de rede, estado de erro amigável e a última busca salva como reserva.
- **Prioridade dos focos (#23):** classificação automática por distância, ocupação do solo, AQI, quantidade de relatos e risco do INPE.
- **Foto do relato (#27, #28, #61):** compressão, remoção dos metadados EXIF, limite de 500 KiB e identificação de envio duplicado pelo hash da foto.
- **Agrupamento de ocorrências (#24):** relatos próximos no espaço e no tempo viram uma ocorrência só, ligada ao foco do INPE mais perto.
- **Fila offline (#29):** relato completo sem internet (foto, localização, descrição e horário), enviado quando a conexão volta.
- **Mapa offline (#19):** cache dos pedaços do mapa já vistos. A IA encontrou a política de uso do OpenStreetMap, que proíbe baixar regiões inteiras, e eu escolhi o caminho que segue a política.
- **Fumaça estimada pelo vento (#25):** com o INPE sem atualizar, o app projeta a fumaça pelo vento da última consulta e continua alertando.
- **Testes automatizados (#30):** mapeamento dos 5 cenários pedidos e o teste que faltava (timeout do INPE).

## Revisão e organização do time

A IA também me ajudou a revisar os Pull Requests de outras integrantes e a manter o projeto organizado:

- **Revisões:** mapa de focos (#54), câmera (#56), Firebase (#59), Home com qualidade do ar (#63) e tela de entrada (#64). Os comentários foram curtos e objetivos, apontando o que precisava mudar e por quê, como as regras do Firestore no #59 e a localização fixa em Aracaju no #63.
- **Kanban:** correção de cards movidos à mão, responsáveis, labels e milestone.
- **Comparação com o enunciado:** o app foi comparado com os requisitos das Unidades I e II. Daí saíram a reabertura da #17, a atualização da #18 e da #22 e as issues #67 a #70 (documentação, id do app, segurança do Firebase e teste em smartphone básico).

## Resolução de erros e conflitos

A IA auxiliou na análise de logs, na correção de erros de compilação e de testes, e na resolução de conflitos de merge, principalmente no `CHANGELOG.md` e nos arquivos do mapa, que vários PRs alteravam ao mesmo tempo (#56, #59 e #66). Em todos os casos, as duas versões foram preservadas e o projeto foi validado de novo antes do envio.

Também houve erros da própria IA que precisaram de correção:

- um script que ela usou para editar arquivos quebrou textos do código Dart, e o erro apareceu na compilação;
- alguns prints das telas saíram cortados e foram refeitos;
- um teste no navegador rodou numa versão antiga do app, e o resultado foi descartado e refeito na versão certa.

Esses casos reforçam a necessidade de revisar e testar tudo o que a ferramenta produz.

## Resultados

- Dezoito Pull Requests meus incorporados à branch principal (`main`) na Unidade II.
- Implementações alinhadas à Clean Architecture e ao Riverpod, com a documentação de cada funcionalidade em `/docs`.
- Ampliação da cobertura de testes automatizados.
- Último PR (#66) validado com 170 testes aprovados no projeto, sem problemas identificados pelo Flutter Analyze.

## Considerações finais

A utilização da inteligência artificial contribuiu para a produtividade, a aprendizagem e a qualidade das minhas implementações. As decisões de produto e de escopo foram minhas, como seguir a política do OpenStreetMap no mapa offline e quando abrir cada PR. Os commits e os PRs só foram enviados com a minha aprovação. Todo código sugerido foi revisado, executado e testado, mantendo a responsabilidade humana pelas decisões técnicas e pela integração das funcionalidades ao projeto.

A validação em ambiente real permanece necessária, mesmo após a aprovação dos testes automatizados, principalmente num celular Android básico (#70).
