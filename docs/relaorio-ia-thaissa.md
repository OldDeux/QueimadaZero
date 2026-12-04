Relatório de utilização de Inteligência Artificial: QueimadaZero

Ferramenta utilizada: Claude (Anthropic), via chat no navegador e no celular
Modelo: Claude Sonnet 5.5
Etapa: Unidade II
Atribuição: #11, Tela de focos de queimada (mapa com mapa de calor)

Utilização da IA

O Claude foi utilizado como apoio técnico e de aprendizado no desenvolvimento da minha tarefa no QueimadaZero. Diferente de uma ferramenta que trabalha direto no repositório, ele atuou por conversa: eu enviava prints, mensagens de erro e o conteúdo dos arquivos, e ele explicava, sugeria código e orientava os próximos passos. Eu executava tudo no meu computador e validava o resultado.

A tarefa desenvolvida com auxílio da IA foi a tela de focos de queimada (#11), entregue no PR #54. As principais etapas foram:

Preparação do ambiente: instalação do Git e do Flutter no Windows, clonagem do repositório pelo VS Code, criação da branch feature/tela-focos-11 e interpretação de erros do terminal (PowerShell, flutter fora do PATH, pub get travado por outro processo).
Entendimento do projeto: a partir de docs/arquitetura.md, docs/focos.md e do pubspec.yaml, a IA explicou a Clean Architecture por feature, o uso do Riverpod e o focosAtivosProvider. Também ajudou a identificar o que já estava pronto na #16 (agrupamento de detecções do mesmo fogo e classificação de risco) e o que faltava na #11.
Escolha dos pacotes: flutter_map, latlong2, flutter_map_heatmap e flutter_map_marker_cluster, que cobrem mapa, mapa de calor e marcadores agrupados.
Implementação: o widget FocosMapa, com mapa do OpenStreetMap, mapa de calor com gradiente laranja-vermelho ponderado pelo risco, marcadores agrupados (cluster), cor por nível de risco e, ao tocar no foco, o local e o risco escritos. Também a troca da lista pelo mapa no mapa_page.dart.
Entrega: orientação sobre commit, push, abertura do Pull Request e redação da descrição, com o que está pronto e o que ficou pendente.
Validação
O flutter analyze rodou sem erros, apenas com os avisos deprecated_member_use que já existiam em todo o projeto.
O app foi executado no Chrome e carregou focos reais do INPE perto de mim (São Cristóvão e Nossa Senhora do Socorro, SE), exibidos na tela de alerta de proximidade e na lista.
O PR #54 foi criado com 1 commit e 4 arquivos alterados, com o Marcos indicado como revisor.
Resolução de erros

A IA auxiliou na leitura de mensagens de erro e na correção de problemas durante o desenvolvimento:

instalação do Flutter e do Git, e o pub get que falhou porque o arquivo engine.realm estava em uso por outro processo;
comandos de terminal com sintaxe diferente entre cmd e PowerShell;
confusão entre a pasta do ZIP (QueimadaZero-main) e a pasta clonada, resolvida abrindo a pasta correta no VS Code;
erro de gradiente no mapa de calor, que aceita apenas cores básicas, corrigido na segunda versão do código;
linha do mapa_page.dart que ficou desformatada na edição, corrigida substituindo o arquivo.

Também houve limitações da própria IA que precisaram de correção:

ela não executou o código, então a primeira versão do FocosMapa podia ter incompatibilidade com o plugin do mapa de calor, e foi preciso conferir pelo flutter analyze;
alguns comandos foram passados com a sintaxe errada para o terminal em uso;
ela afirmou que o mapa estava aparecendo antes de eu confirmar, e só depois dos prints ficou claro que o app ainda rodava a versão antiga.

Esses casos reforçam a necessidade de revisar e testar tudo o que a ferramenta produz.

Pendências

Itens que ficaram fora do PR e foram registrados na descrição:

Denúncias dos usuários no mapa: o app ainda não tem fonte de dados para ler relatos de outras pessoas.
AsyncValueView: o mapa usa .when simples, sem o aviso de offline e de dados salvos do padrão do projeto.
Testes em test/features/focos/.
Teste visual do mapa: ficou pendente porque o Chrome bloqueou a localização na porta usada no teste.
Mapa offline: é a issue #19.
Resultados
Um Pull Request (#54) aberto para a #11, com mapa, mapa de calor laranja-vermelho, marcadores agrupados e indicação do risco de cada foco.
Implementação alinhada à Clean Architecture e ao Riverpod, reaproveitando o focosAtivosProvider da #16.
Aprendizado prático de configuração de ambiente Flutter, fluxo de branch e Pull Request no GitHub.
Considerações finais

A IA contribuiu para a produtividade e para a minha aprendizagem, principalmente por eu estar configurando o ambiente e conhecendo o projeto pela primeira vez. As decisões de escopo foram minhas, como entregar o PR com o que estava pronto e listar o restante como pendente. O código foi revisado e executado por mim antes do envio, e a revisão final cabe ao Marcos. A validação visual do mapa em ambiente real permanece necessária, assim como a conclusão dos itens pendentes.

Se quiser, posso ajustar o tom ou o tamanho, ou gerar esse texto em um arquivo Word ou PDF.
