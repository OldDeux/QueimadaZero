# Changelog

Registro das alterações realizadas no projeto **QueimadaZero**.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

## [0.32.0] - 2026-12-03

Filtros e status em "Meus relatos" (#82).

### Adicionado

* Status dos relatos enviados, como a decisão do grupo: "Confirmado" quando o relato está num grupo com foco do INPE ou com outros relatos perto (#24), "Não confirmado" quando passam 24 horas sem isso, e "Enviado" enquanto espera.
* A confirmação fica guardada no celular, para o relato continuar confirmado depois que sai do agrupamento.
* Filtros Todos, Enviados, Confirmados e Não confirmados, como a tela 12 do protótipo.
* Cards dos enviados com a descrição, a data, o protocolo (#81) e o selo do status, e o quadro "Como funciona a confirmação".
* Ao enviar, a fila guarda no celular a posição, a hora e a descrição do relato (sem a foto), para o status e para os detalhes (#83).
* Testes da regra do status, dos detalhes guardados, da fila guardando os detalhes, dos filtros e da confirmação guardada.

### Alterado

* O quadro "Como funcionam os status" virou "Como funciona a confirmação", com os quatro status.

---

## [0.31.0] - 2026-12-03

Tela de relato enviado (#81).

### Adicionado

* Tela "Obrigado por avisar!" depois de enviar um relato novo, como a tela 11 do protótipo: protocolo, hora do relato e os botões "Acompanhar relato" e "Voltar ao mapa".
* A tela acompanha a fila e muda sozinha: "Enviando relato", "Relato enviado" (quando sai da fila) ou "Relato guardado" (esperando internet).
* Protocolo curto no formato `#QZ-2026-A1B2C3`, tirado do hash da foto, para ser o mesmo em qualquer tela.
* O voltar do celular nessa tela leva ao mapa, e não de volta ao formulário.
* Testes da tela, do protocolo e da ida do formulário para a confirmação.

### Alterado

* Ao enviar um relato novo, o app abre a confirmação em vez do aviso rápido em "Meus relatos". Relato repetido continua com o aviso.

---

## [0.30.0] - 2026-12-03

Leitura das ocorrências do Firestore (#26).

### Adicionado

* Leitura das `ocorrencias` de todas as pessoas, com a sessão anônima. O `RelatosFirebaseRepository` traz as das últimas 24 horas (até 500) e deixa só as que estão na área de busca.
* Com isso, o agrupamento (#24), a contagem de relatos na prioridade dos focos (#23) e a fumaça vista só pelas pessoas no mapa (#11) passam a usar dados reais, e não só os do modo de demonstração.
* Testes da leitura, do filtro da área, dos erros e dos relatos reais entrando no agrupamento.

### Alterado

* `docs/agrupamento-relatos.md`, `docs/envio-anonimo.md` e `docs/modelagem-firestore.md` explicam a leitura.

---

## [0.29.0] - 2026-12-03

Envio anônimo do relato ao Firebase (#26).

### Adicionado

* Envio dos relatos da fila ao Firestore, com sessão anônima do Firebase Auth. Cada relato cria `denuncias/{hash}` e `ocorrencias/{hash}` no mesmo lote, no formato das regras da #8: foto, GPS, descrição e horário, sem o UID nem o nome de quem relatou.
* Hash de segurança: o id dos documentos é o SHA-256 da foto. As regras conferem o hash com os bytes da foto e recusam o mesmo relato duas vezes.
* Se as regras recusarem porque o relato já está no servidor, o app conta como enviado e tira da fila. Sem internet ou com demora acima de 20 segundos, o relato continua na fila.
* `docs/envio-anonimo.md`, com os campos enviados, o anonimato, o hash e os erros.
* Testes dos documentos (campos, hash, tipos e descrição), dos erros do envio e da fila enviando pelo Firebase.
* Pacotes `firebase_auth` e `cloud_firestore`.

### Alterado

* O cache offline do Firestore fica desligado, porque os relatos sem internet já esperam na fila do app (#29).
* "Meus relatos" deixa de avisar que o envio está em desenvolvimento.

### Observações

* A foto vai em bytes no Firestore, e não no Storage, por causa do plano Spark (decisão da #8).

---

## [0.28.0] - 2026-12-03

Qualidade do ar com atualização a cada 5 minutos e a aba completa (#17).

### Adicionado

* Atualização automática da qualidade do ar a cada 5 minutos, como pede o enunciado. O card da Home e a aba usam o mesmo provider, então a API é chamada uma vez só.
* Aba "Qualidade do ar" no lugar da tela "Em construção", como a tela do protótipo: local consultado, índice grande com o nível, escala com o nome das 5 faixas, orientação, MP2.5, card "O que fazer agora" com 3 cuidados para cada nível e o botão "Ver orientações de proteção", que abre as dicas.
* Na aba, puxar para baixo atualiza. Sem dado nenhum, aparece o erro com "Tentar novamente"; com dado salvo, aparece o horário dele.
* Testes da aba, da atualização a cada 5 minutos, dos cuidados de cada nível e do índice na prioridade dos focos.

### Alterado

* O índice da qualidade do ar entra na prioridade dos focos (#23), pelo `indiceQualidadeArProvider`.
* A escala das 5 faixas virou o widget `EscalaQualidadeAr`, usado no card e na aba.

---

## [0.27.0] - 2026-12-02

Home com o card de qualidade do ar (#10).

### Adicionado

* Feature `qualidade_ar` completa na Clean Architecture: entidade `QualidadeAr` com 5 níveis (Boa, Moderada, Ruim, Muito ruim e Péssima), caso de uso `BuscarQualidadeAr` (usa a `Posicao` da feature `localizacao`), fonte de dados da Open-Meteo (CAMS) com timeout de 10 segundos e repositório que converte as falhas de rede e de servidor.
* A qualidade do ar é a da posição do GPS (#20), como na lista de focos. Sem localização, usa Aracaju. A posição é arredondada (uns 1 km) para não consultar a API a cada passo.
* Último dado salvo no celular, como no cache dos focos: se a API falhar, o card mostra esse dado com o horário dele, desde que tenha sido medido a até 20 km dali.
* Card branco no topo da Home com "QUALIDADE DO AR · PERTO DE VOCÊ" (ou "· ARACAJU"), ícone na cor do nível, nome do nível, índice AQI à direita, escala com as 5 faixas marcando a atual e o horário da atualização. O verde só aparece para o ar bom.
* Estados do card: carregando, dado atual com o horário da medição, dado salvo com o horário quando a API falha, e erro amigável com "Tentar novamente".
* Logo e nome "QueimadaZero" no topo da Home.
* Testes dos níveis, da fonte de dados (resposta, erro HTTP, formato inesperado, sem conexão e timeout), do repositório com o dado salvo, da posição do GPS e de Aracaju, do contraste das cores e dos estados do card.

### Alterado

* Na Home, o card de qualidade do ar fica acima do mapa e da lista, com o botão "Estou vendo fumaça" fixo embaixo.
* O aviso "Ative a localização" rola quando a tela é baixa, para não cortar.
* Os testes que abrem o app inteiro usam uma qualidade do ar falsa, para não depender da internet.

### Observações

* O cache completo, com leitura offline first, é da issue #18 e a atualização a cada 5 minutos, da #17.
* O alerta de proximidade continua a 2 toques pelo sino do topo.

---

## [0.26.1] - 2026-12-02

Modelagem do Firestore para a Unidade II.

### Adicionado

* `docs/modelagem-firestore.md` com o esquema das coleções, as regras de acesso, o fluxo da fila offline e o mapeamento das entidades Dart previsto para a integração com o Firestore.

### Alterado

* `README.md` com o link para a modelagem e o registro da contribuição na Unidade II.

---

## [0.26.0] - 2026-12-02

Tela de entrada com o nome (#9).

### Adicionado

* Feature `usuario` na Clean Architecture: entidade `Usuario` com a regra do nome (obrigatório, com letras, de 2 a 40), casos de uso `Entrar`, `BuscarUsuario` e `Sair`, e o nome salvo no celular com o `shared_preferences`.
* Tela "Como podemos te chamar?" na primeira vez que o app abre, com o campo de nome em alto contraste, o aviso de que o nome fica só no celular e de que os relatos continuam anônimos, e o botão "Entrar".
* Nas configurações, o card "Você" com o nome e o botão "Sair", que volta para a tela de entrada.
* Testes da regra do nome, do repositório e do fluxo: primeira vez, nome vazio, entrar, quem já entrou, erro ao salvar e sair.

### Alterado

* O roteador manda para a tela de entrada enquanto não houver nome salvo. Enquanto lê o nome, o app mostra só o fundo, sem piscar outra tela.
* Os testes que abrem o app inteiro já começam com alguém que entrou.
* `justificativas.md` e `navegacao.md`: a decisão de não ter login mudou para a entrada só com o nome, a pedido da professora.

---

## [0.25.0] - 2026-12-02

Fumaça estimada pelo vento (#25).

### Adicionado

* Vento atual da Open-Meteo, buscado e guardado junto com os focos.
* Caso de uso `EstimarFumaca`: com os focos salvos, projeta a fumaça pelo vento e pelo tempo sem dados novos, até 6 horas e 30 km. A regra está em `docs/fumaca-vento.md`.
* O alerta de proximidade mede até a fumaça estimada e avisa que é estimativa.
* Faixa da fumaça no mapa, "fumaça estimada a" na lista e o vento usado no aviso dos focos salvos.
* 20 testes: estimativa, vento da Open-Meteo, cache do vento, alerta e tela.

## [0.24.0] - 2026-12-02

Mapa sem internet (#19).

### Adicionado

* Os pedaços do mapa já vistos ficam guardados no celular por até 30 dias e abrem sem internet ou com o servidor fora do ar. Com internet, o app confere os vencidos com a ETag, como pede a política do OpenStreetMap. A regra está em `docs/mapa-offline.md`.
* Pacotes `flutter_map_cache`, `dio`, `dio_cache_interceptor`, `http_cache_hive_store` e `path_provider`.
* 5 testes do mapa salvo.

### Alterado

* O `main` abre o mapa salvo antes do app. Se não conseguir, o mapa funciona só com internet.

## [0.23.0] - 2026-12-02

Configuração do Firebase (#8).

### Adicionado

* Inicialização do Firebase Core no Android e na Web, com o plugin Google Services no Gradle para o Android.
* SDK nativo do Firebase Cloud Messaging incluído no build Android.
* Regras do Firestore para criar denúncias com Auth anônimo, sem UID no documento e com validação do formato do hash.
* Foto opcional de até 500 KiB em bytes no Firestore, com exclusão do campo dos índices, para manter o projeto no plano Spark.
* Comparação do hash da denúncia com o SHA-256 dos bytes quando há foto.
* Coleção `ocorrencias` com hash, localização e horário do relato para leitura autenticada. A denúncia e a ocorrência usam o hash como ID e são criadas juntas. A denúncia guarda também o horário de recebimento do servidor e aceita descrições de até 200 caracteres.
* 13 testes no emulador de Auth e Firestore, cobrindo leitura, gravação em lote, duplicidade, horários, descrição, hash, UID e os limites da foto.
* Auth anônimo habilitado e Firestore configurado na região de São Paulo. As regras e os índices foram publicados e validados com dados fictícios, removidos após o teste.

## [0.22.2] - 2026-12-02

Testes automatizados (#30).

### Adicionado

* Teste do timeout do INPE: a consulta que demora demais vira `NetworkException`. O `FocosInpeDataSource` aceita um `limite` menor só para o teste.
* `docs/testes-automatizados.md`, com os testes de cada um dos 5 cenários da #30.

## [0.22.1] - 2026-12-02

Limite da foto do relato (#27).

### Corrigido

* A foto tratada nunca passa de 500 KiB. Antes, se nem a qualidade 50 coubesse, ela era usada assim mesmo, e as regras do Firestore (#8) recusariam o envio. Agora o lado da foto encolhe 20% por vez até caber.
* 1 teste com uma foto cheia de detalhes, que não cabe só baixando a qualidade.

## [0.22.0] - 2026-12-01

Fila de relatos sem internet (#29).

### Adicionado

* Casos de uso `EnfileirarRelato` e `EnviarFila`: o relato fica guardado no celular com foto, posição, descrição e hora, e sai quando a conexão volta, sem duplicar (#28). A regra está em `docs/fila-relatos.md`.
* `EnviadorFila`, que tenta enviar ao voltar a rede, a cada 2 minutos e pelo botão "Tentar enviar agora".
* Pacote `connectivity_plus`, para saber quando a rede volta.
* Botão "Enviar relato" na tela "Estou vendo fumaça", com a localização atual e a descrição.
* Seção "Esperando envio" em "Meus relatos", com o status "Na fila" e as tentativas.
* Contrato `EnvioRelatosRepository` e envio de mentira no modo de demonstração. O envio real chega com o Firestore (#26).
* 15 testes: fila, reenvio ao reconectar, sem duplicar, fila cheia, tela de relato e "Meus relatos".

### Alterado

* Os testes da tela de relato passam a usar a localização de teste e um roteador, por causa do envio.

---

## [0.21.0] - 2026-12-01

Agrupamento de relatos de fumaça (#24).

### Adicionado

* Caso de uso `AgruparRelatos`: junta os relatos a até 3 km e 6 horas um do outro e liga cada grupo ao foco do INPE a até 5 km. A regra está em `docs/agrupamento-relatos.md`.
* A quantidade de relatos do foco entra na prioridade (#23) e aparece na lista e no detalhe do foco no mapa.
* Fumaça relatada sem foco do INPE: nuvem no mapa e seção própria na lista.
* Contrato `RelatosRepository` e relatos de exemplo no modo de demonstração. A fonte real chega com o Firestore (#26).
* 10 testes: grupos por distância e tempo, ligação ao foco, soma por foco, janela de 24 horas, falha da fonte e a lista com os relatos.

### Alterado

* O `denunciasPorFocoProvider` lê a contagem do agrupamento em vez de devolver sempre `null`.

---

## [0.20.0] - 2026-12-01

Mapa de focos (#11).

### Adicionado

* Mapa dos focos com OpenStreetMap (`flutter_map`), mapa de calor no gradiente laranja-vermelho da paleta e marcadores agrupados.
* Cor do marcador pela prioridade (#23) e, ao tocar, município, distância, risco, hora e prioridade.
* Seletor "Mapa / Lista" na tela inicial. A lista continua disponível como caminho acessível.
* Crédito do OpenStreetMap no mapa, exigido pela política de uso.
* `priorizarFocosProvider`, que dá a mesma ordem e a mesma prioridade à lista e ao mapa.
* 4 testes do mapa: marcadores com prioridade, detalhe do foco, dados salvos e troca entre mapa e lista.

### Pendente

* Relatos dos usuários no mapa, depois do Firebase (#8, #26).
* Mapa baixado para uso offline (#19).

---

## [0.19.0] - 2026-12-01

Foto no relato de fumaça (#12).

### Adicionado

* Captura de foto pela câmera e seleção pela galeria com `image_picker`, limitada a 1600 px já na captura.
* Caso de uso `CapturarFoto`, que tira a foto e já a prepara com o `PrepararFoto` (#27), com `CameraDataSource` e `CameraRepository` nas camadas de dados e domínio.
* Pré-visualização da foto tratada, com opção de trocar ou remover.
* Tratamento de erros (`CameraFailure`) e cancelamento da captura.
* Testes automatizados da integração da foto.

### Pendente

* Integração e confirmação da localização GPS.
* Envio e armazenamento das ocorrências.

---

## [0.18.0] - 2026-12-01

Classificação automática da prioridade dos focos (#23).

### Adicionado

* Caso de uso `ClassificarPrioridade`, que classifica cada foco em prioridade alta, média ou baixa pela distância da pessoa, pela ocupação do lugar, pela qualidade do ar, pelos relatos de fumaça e pelo risco do INPE. Os fatores sem fonte saem da conta. A fórmula e os pesos estão em `docs/prioridade-focos.md`.
* Ocupação do solo de cada foco (área urbana, lavoura ou pasto, vegetação nativa), lida do campo `vegetacao` do INPE.
* Selo "Prioridade" na lista de focos e no alerta de proximidade.
* `indiceQualidadeArProvider` e `denunciasPorFocoProvider`, que ficam `null` até a qualidade do ar (#10) e o agrupamento de ocorrências (#24) existirem.
* 15 testes: nota de cada fator, níveis, fator sem fonte, leitura da vegetação do INPE, cache antigo, ordem dos alertas e da lista.

### Alterado

* A lista de focos vem do mais importante para o menos importante, e não mais do mais perto.
* Com vários focos novos de uma vez, o alerta que abre é o do foco mais importante.

---

## [0.17.0] - 2026-11-30

Detecção de relatos duplicados (#28).

### Adicionado

* `IdentificadorRelato`, o SHA-256 da foto tratada, para servir de id do documento no Firestore (#26). A mesma foto gera sempre o mesmo identificador.
* Casos de uso `RelatoJaEnviado` e `RegistrarEnvio`, com o registro dos envios guardado no celular (os 200 mais recentes). Com eles, tocar duas vezes em "Enviar" ou reenviar da fila (#29) não grava o mesmo relato de novo.
* Pacote `crypto`.
* 9 testes: identificador estável, fotos diferentes, reenvio reconhecido, falha de leitura e de gravação, limite do registro e tratamento da mesma foto com o mesmo resultado.

---

## [0.16.0] - 2026-11-30

Compressão da foto do relato e remoção dos metadados (#27).

### Adicionado

* Caso de uso `PrepararFoto`, que trata a foto do relato antes de enviar ou enfileirar:
  * aplica a rotação gravada pela câmera;
  * reduz o lado maior para 1600 px;
  * apaga todo o EXIF, inclusive a localização, a data e o modelo do celular;
  * gera um JPEG de até 500 KB, baixando a qualidade de 80 até 50 se precisar.
* O processamento roda fora da thread da interface, para a tela não travar.
* Falha `ImagemFailure` para arquivos que não são imagem ou estão corrompidos.
* `prepararFotoProvider`, para o fluxo "Estou vendo fumaça" (#12) usar depois de tirar a foto.
* Pacote `image`.
* 9 testes: remoção do EXIF, tamanho, rotação, foto pequena, outros formatos e foto inválida.
* `docs/foto-relato.md`.

---

## [0.15.0] - 2026-11-30

Focos de queimada do INPE com tratamento de falhas (#16).

### Adicionado

* Busca dos focos no GeoServer do INPE, com todos os satélites, só na região da pessoa (30 km em volta) e com timeout de 15 segundos.
* Foco ativo é o detectado nas últimas 24 horas. As detecções do mesmo fogo, a até 2 km umas das outras, viram um foco só, para o alerta (#21) não repetir a cada passagem do satélite.
* Risco do foco convertido nas faixas do INPE, com o nível "Indefinido" quando o INPE não calculou o risco.
* Atualização automática a cada 10 minutos.
* Falta de rede, erro 500 e resposta inválida viram falhas, sem quebrar o app. Nesses casos, o app mostra a última busca salva da mesma região, com o aviso "Não foi possível atualizar".
* Lista "Focos perto de você" na tela inicial, com fonte, hora da atualização, distância, risco e os estados sem focos, sem localização e sem conexão, até o mapa (#11) ficar pronto.
* Pacote `http`.
* 27 testes: leitura do GeoJSON, faixas de risco, URL da consulta, erro 500, resposta inválida, falta de rede, raio, janela de 24 horas, cache, agrupamento das detecções e a lista na tela.
* `docs/focos.md`.

### Alterado

* O alerta de proximidade (#21) passa a usar os focos reais. Os focos de exemplo continuam disponíveis com `--dart-define=FOCOS_DEMONSTRACAO=true`.
* A fórmula de distância e a formatação de distância e horário saíram de `features/alertas/` para `core/`, porque a feature `focos` também usa.

---

## [0.14.0] - 2026-11-30

Integração da `develop` com a `main` (PR #49).

### Adicionado

* Permissões de internet e de localização (`INTERNET`, `ACCESS_FINE_LOCATION` e `ACCESS_COARSE_LOCATION`) no `AndroidManifest.xml`, necessárias para o GPS (#20) e para as APIs no APK.

### Alterado

* O nome do app no celular passa a ser "QueimadaZero".

### Removido

* `EnvironmentService`, `EnvironmentalData` e `app_provider.dart`, da estrutura antiga da `develop`. A qualidade do ar com a Open-Meteo segue na Clean Architecture, em `features/qualidade_ar/`, pela issue #10. O código do vento continua no histórico da `develop` para a issue #25.
* Modelo `Occurrence` sem uso. O modelo do relato fica para as issues #12 e #26.
* Pacotes que nenhum código usava (`cloud_firestore`, `firebase_core`, `firebase_auth`, `firebase_messaging`, `image_picker`, `path_provider`, `image`, `crypto` e `http`). Cada um entra no PR da issue que for usá-lo.

---

## [0.13.0] - 2026-11-30

Cálculo de distância e alerta de proximidade (#21).

### Adicionado

* Cálculo da distância entre a pessoa e os focos ativos (fórmula de haversine), refeito a cada nova posição do GPS e a cada nova lista de focos.
* Alerta dos focos a até 10 km, com a mensagem "Você está a 3,2 km de uma queimada". Cada foco gera um alerta só uma vez, mesmo depois de fechar e abrir o app.
* Tela do alerta de proximidade, como no protótipo, aberta por cima de qualquer tela, com distância, risco, horário, "Ver no mapa", "Como me proteger", "Marcar como visto" e os alertas anteriores.
* Som e vibração no alerta, com as chaves "Som" e "Vibração" na nova seção Alertas das configurações.
* Histórico de alertas salvo no celular, disponível no `alertasProvider` para a tela de alertas (#14).
* Entidade `Foco` e contrato `FocosRepository` em `features/focos/`, para a integração com o INPE (#16).
* Modo de demonstração com 3 focos de exemplo, ligado só ao gerar o app com `--dart-define=FOCOS_DEMONSTRACAO=true`.
* 13 testes: distância, raio, alerta sem repetição, chegada perto de um foco, som e vibração desligados, localização desligada, histórico e formatação.
* `docs/alertas.md` com as regras do alerta.

### Observações

* Sem a integração do INPE (#16), o app não mostra focos e não gera alertas, a não ser no modo de demonstração.
* O alerta com o app fechado é da issue #22.

---

## [0.12.0] - 2026-11-26

Geolocalização em tempo real com opção de desativar (#20).

### Adicionado

* Feature `localizacao`, nas camadas `domain`, `data` e `presentation`, com os pacotes `geolocator` (GPS) e `shared_preferences` (escolha salva no celular).
* Tela que explica para que o app usa a localização antes de o celular pedir a permissão, como no protótipo. Se a permissão for negada ou o GPS estiver desligado, a tela diz o que fazer.
* Tela de configurações com a chave "Usar minha localização". Ligada, mostra a precisão do GPS e a hora da última posição.
* `VerificarRastreamento`, que os alertas em segundo plano (#21 e #22) devem chamar antes de usar a posição.
* Falha `LocalizacaoFailure` e exceção `LocalizacaoException` em `core/error/`.
* 10 testes de localização, com GPS de mentira: ligar, desligar, "Agora não", permissão bloqueada, GPS desligado no meio do uso e erro ao ler a escolha salva.
* `docs/localizacao.md` com o funcionamento e as regras de privacidade.

### Observações

* A localização começa desligada, e o GPS só é acionado com ela ligada. Ao desligar, o GPS para na hora.
* As permissões do Android entram junto com a pasta `android/`, na issue #35.

---

## [Unreleased]



### Adicionado

* `docs/diagrama-de-classes.md` com o diagrama geral e as visões por domínio da Unidade II, e link para o documento no `README.md`.
* `docs/diagrama-de-casos-de-uso.md` com os atores, casos implementados e limites dos fluxos previstos na Unidade II.
* `docs/escopo.md` com o escopo da Unidade II, o estado dos módulos, os critérios de aceitação e a rastreabilidade entre requisitos e entregas. O `README.md` referencia o documento.
* `docs/eap.md` com a estrutura hierárquica, o dicionário e a rastreabilidade dos pacotes de trabalho. O `README.md` referencia o documento.
* `docs/sprints.md` com o planejamento das entregas, as sprints reconstruídas pelo histórico e as dependências para a validação final. O `README.md` referencia o documento.
* Escopo, EAP, diagramas, modelagem do Firestore e planejamento alinhados aos PRs #73 a #76 da `main`.
* `docs/navegacao.md` atualizado com o fluxo real das abas, alertas, confirmação de GPS, fila de denúncias e roteiro de demonstração da Unidade II.

Primeira etapa da interface de relato de fumaça (#12).

* Implementação visual da tela "Estou vendo fumaça".
* Organização do formulário com foto, localização e descrição opcional.
* Indicação das funcionalidades ainda em desenvolvimento.
* Ajustes de responsividade para dispositivos móveis.
* Testes automatizados da interface.

### Pendente

* Integração real com câmera e GPS.
* Envio e armazenamento das ocorrências.

Primeira etapa da tela de notificações e alertas (#14).

Compilação Web e APK de debug com Docker (#35).

### Adicionado

* Tela de alertas com mensagem de histórico vazio e informação sobre a integração futura das notificações.
* Tela de meus relatos com estado vazio e explicação dos status `Enviado` e `Na fila`.
* Testes de interface e adaptação em telas pequenas.

* Plataforma Android gerada para o projeto Flutter (`app/android/`).
* Serviço `flutter-android` no Docker Compose, com Java e Android SDK, separado da imagem usada no desenvolvimento Web.
* Comandos no README para gerar Web, compilar APK de debug e instalar no celular.

### Validado

* `flutter build web` e `flutter build apk --debug` concluídos com sucesso pelo Docker.
* APK instalado e aberto em um celular Android; navegação entre as telas verificada em 26/11/2026.
* Validação Android (#70, 04/12/2026): APK de release `app-arm64-v8a-release.apk` gerado pelo Docker com `--target-platform android-arm64 --split-per-abi`, com 23,8 MB e tempo de compilação de 612,8 segundos.
* Compatibilidade mínima confirmada diretamente no APK: Android 7.0 (API 24), com SDK alvo e de compilação API 36 (Android 16).
* Funcionamento geral aprovado em aparelho físico Samsung Galaxy A55 5G, com 8 GB de RAM e 256 GB de armazenamento (Android 17 e One UI 9.0 informados durante a validação).
* CI da `main` após o PR #91: 288 testes aprovados e análise estática sem problemas.
* Evidências, procedimento de compilação e limitações registrados em `docs/validacao-android.md`.

### Pendente

* Integração com alertas e denúncias reais e armazenamento offline.
* Validação específica em smartphone básico ou emulador com pouca memória, com registro individual dos testes de abertura, mapa e envio de relato (#70).

### Alterado

* Revisão final das justificativas, requisitos, arquitetura e documentação técnica da Unidade II conforme a implementação e as pendências verificadas ([#67](https://github.com/OldDeux/QueimadaZero/issues/67)). A numeração existente foi conferida após a integração e preservada por estar sem duplicatas.

* Troca do `applicationId` e do `namespace` do Android para `br.com.queimadazero.app` (#68).

Atualização da documentação da Unidade II (#31).

* `docs/requisitos.md`: situação das funcionalidades em relação às issues e aos PRs atuais.
* `docs/personas.md`: relação de Ana Maria e Joaquim com as telas implementadas e planejadas.
* `docs/pesquisa.md`: revisão do portal de dados do INPE e do papel do Prevfogo/IBAMA.
* `docs/justificativas.md`: decisões de interface, estado e integrações técnicas da Unidade II.
* `README.md`: contribuições registradas e instruções para executar o Flutter Web pelo Docker.

---

## [0.11.0] - 2026-11-25

Tela de dicas respiratórias (#13).

### Alterado

* A tela de orientações agora separa os cuidados do dia a dia das dicas para pessoas com asma ou DPOC, em cards com destaques visuais.
* Conteúdo e navegação seguem o tema de alto contraste do aplicativo.

### Adicionado

* Aviso de que as dicas ficam disponíveis sem internet, usando a fonte local já existente.
* Testes para a exibição das dicas e o destaque dos grupos de risco.

---

## [0.10.0] - 2026-11-24

Navegação entre as telas e tema de alto contraste (#15).

### Adicionado

* Navegação com o pacote `go_router`: menu inferior com 4 abas (Mapa, Meus relatos, Qualidade do ar e Orientações) e as telas de relato, alertas e configurações abrindo por cima do menu.
* Sino (alertas) e ajustes (configurações) no topo das abas, com descrição para o leitor de tela.
* Telas provisórias de mapa, relato, meus relatos, qualidade do ar, alertas e configurações, indicando a issue que implementa cada uma.
* Tema claro de alto contraste em `core/theme/`, com a paleta de `docs/justificativas.md`, botões de 56px de altura e o gradiente laranja → vermelho do mapa de calor.
* Fonte Manrope do protótipo em `app/assets/fonts/` (pesos 400 a 800), incluída no app para funcionar offline, com a licença OFL.
* Testes de contraste (WCAG), de fonte, de navegação entre as telas e de rótulos do menu em uma linha num celular de 375px.
* `docs/navegacao.md` com o diagrama do fluxo e a tabela de rotas.

### Alterado

* O app abre no Mapa, e não mais nas dicas.
* O teste de abertura do app foi substituído pelos testes de navegação.

---

## [0.9.0] - 2026-11-19

Gerência de estado com Riverpod (#7).

### Adicionado

* Pacote `flutter_riverpod` 3.5.0 para gerência de estado e injeção de dependências.
* `AsyncValueView` em `core/presentation/`, que mostra os estados padrão de toda tela: carregando, sucesso, erro e offline, com o botão "Tentar novamente".
* Providers da feature `dicas` em `presentation/providers/dicas_providers.dart`.
* 2 testes da tela de dicas: estado offline e recarga pelo botão "Tentar novamente" (8 testes no total).
* Justificativa da escolha do Riverpod em `docs/justificativas.md`.

### Alterado

* A tela de dicas passa a ser um `ConsumerWidget` que observa o `dicasProvider`.
* `Failure` passa a implementar `Exception`, e o `Result` ganha o `getOrThrow()`, para a falha virar o estado de erro do provider.
* A nova tentativa automática do Riverpod foi desligada no `main.dart`, para uma API fora do ar não ser chamada de novo sem o usuário saber.
* `docs/arquitetura.md` e a seção "Organização do código" de `docs/justificativas.md` atualizadas para a Clean Architecture com Riverpod.

### Removido

* `injection.dart` e a classe `AppDependencies`, substituídos pelos providers.

---

## [0.8.0] - 2026-11-19

CI no GitHub Actions (#36).

### Adicionado

* Workflow `.github/workflows/ci.yml` que roda em todo PR e push para a `main`: verifica a formatação, roda o `flutter analyze` e o `flutter test`.
* A versão do Flutter do CI é lida do `Dockerfile`, para ficar igual à do ambiente local.
* Selo do CI e instruções de formatação no `README.md`.

---

## [0.7.0] - 2026-11-13

Estrutura do app com Clean Architecture (#6).

### Adicionado

* Estrutura de pastas por feature (`alertas`, `denuncia`, `dicas`, `focos`, `qualidade_ar`), cada uma com as camadas `domain`, `data` e `presentation`.
* `core/` com as falhas (`Failure`), as exceções da camada de dados (`AppException`), o tipo `Result` e o contrato `UseCase`.
* Feature `dicas` completa como exemplo de ponta a ponta: entidade, contrato, caso de uso, fonte local, modelo, repositório e tela.
* `injection.dart` como ponto único de ligação das camadas, com injeção manual até a decisão da issue #7.
* 6 testes automatizados: caso de uso, repositório (incluindo a conversão de erro em falha), modelo e abertura do app.
* `docs/arquitetura.md` com as regras das camadas e o passo a passo para criar uma funcionalidade.

### Alterado

* Nome do pacote de `app` para `queimada_zero`.
* Remoção do app de exemplo (contador) gerado pelo Flutter. A tela inicial provisória passa a ser a de dicas.

---

## [0.6.0] - 2026-11-13

Ambiente de desenvolvimento com Docker (#34).

### Adicionado

* `Dockerfile` com o Flutter 3.47.9 (Dart 3.13.7), a mesma versão usada para criar o projeto em `app/`, com download conferido por checksum.
* `docker-compose.yml` com o serviço `flutter`, que compartilha a pasta `app/` com o container e guarda os pacotes no volume `pub-cache`.
* Seção **Ambiente de desenvolvimento** no `README.md`, com os comandos de `pub get`, `analyze` e `test` pelo container.

### Observações

* A imagem `cirruslabs/flutter` foi descartada porque ainda não publica o Flutter 3.47, exigido pelo `pubspec.yaml` do projeto.
* O container não roda emulador; o APK e a versão web ficam para a issue #35.

---

## [0.5.0] - 2026-11-13

Início da **Unidade II — Planejamento do desenvolvimento do aplicativo**.

### Adicionado

* Criação de 26 issues (#6 a #31) a partir dos requisitos da Unidade II, cada uma com checklist do que deve ser entregue.
* Criação do milestone **Unidade II** para agrupar as issues da entrega.
* Criação das labels por área: `área: arquitetura`, `área: telas`, `área: apis`, `área: firebase`, `área: alertas`, `área: denúncia`, `área: offline` e `testes`.
* Criação do Project público [QueimadaZero - Unidade II](https://github.com/users/marcos-grocha/projects/4), com todos os integrantes como colaboradores.
* Quadro Kanban com as colunas **Backlog geral**, **Em desenvolvimento**, **Em review** e **Concluído**.

### Fluxo de trabalho

* Cada PR deve citar a issue com `Closes #N` na descrição. O template de PR (`.github/pull_request_template.md`) já traz esse campo.
* Regras automáticas do Project:
  * item adicionado ao Project vai para **Backlog geral**;
  * PR ligado a uma issue leva o card para **Em review**;
  * PR mergeado ou issue fechada vai para **Concluído**;
  * issue reaberta volta para **Em desenvolvimento**.
* Só a movimentação para **Em desenvolvimento**, ao começar uma tarefa, é manual.
* Dependências entre as issues foram registradas como "blocked by", indicando a ordem de desenvolvimento.
* O template de issue **Tarefa** (`.github/ISSUE_TEMPLATE/tarefa.yml`) adiciona a issue nova ao Project automaticamente.
* PRs e issues criadas sem o template não aparecem para seleção na lateral, pois o Project pertence à conta `marcos-grocha` e não pode ser vinculado ao repositório do `OldDeux`. Eles devem ser adicionados pelo próprio Project, em **+ Add item** colando o link, ou pela linha de comando: `gh project item-add 4 --owner marcos-grocha --url <link>`.
* Ao abrir um PR, adicioná-lo ao Project e movê-lo para **Em review**.

---

## [0.4.0] - 2026-09-30

Início da **Atividade 04 — Prototipação**.

### Adicionado

* Criação do protótipo de baixa fidelidade em `docs/prototipoBaixaFidelidade.pdf`.
* Criação do protótipo de alta fidelidade em `docs/prototipoAltaFidelidade.pdf`.
* Criação do arquivo `docs/justificativas.md` com as justificativas das decisões de UI/UX.
* Definição dos fluxos principais de navegação entre as telas.
* Representação das principais funcionalidades e requisitos do QueimadaZero nos protótipos.
* Aplicação da identidade visual, cores, tipografia, componentes e elementos visuais no protótipo de alta fidelidade.

### Alterado

* Atualização do `README.md` com as responsabilidades dos integrantes referentes à Atividade 04.

---

## [0.3.0] - 2026-09-15

Início da **Atividade 03 — Funcionalidades e Requisitos**.

### Adicionado

- Criação do arquivo `docs/requisitos.md` com a definição das funcionalidades, requisitos funcionais, requisitos não funcionais, CRUD e priorização.
- Definição de 9 funcionalidades do QueimadaZero, com descrição, necessidade do usuário atendida, justificativa e prioridade.
- Definição de 15 requisitos funcionais (RF01 a RF15).
- Definição de 10 requisitos não funcionais (RNF01 a RNF10).
- Identificação das operações de CRUD aplicáveis ao projeto, com exemplo detalhado da notificação de fumaça.
- Priorização das funcionalidades em essenciais, importantes e secundárias.
- Relação das funcionalidades com as personas Ana Maria e Joaquim Ferreira.
- Identificação da funcionalidade considerada mais importante do projeto (F05 — Alertas de proximidade) e sua justificativa.
- Preparação da apresentação da Atividade 03 em `docs/apresentacaoRequisitos.pdf`.

### Alterado

- Atualização do `README.md` com as responsabilidades de cada integrante referentes à Atividade 03 e complemento da lista de arquivos de documentação.

---

## [0.2.0] - 2026-09-10

Início da **Atividade 02 — Pesquisa, Benchmark e Personas**.

### Adicionado

- Criação do arquivo `docs/pesquisa.md` para reunir informações sobre o problema, necessidades dos usuários e dados relevantes para o desenvolvimento do aplicativo.
- Criação do arquivo `docs/benchmark.md` para análise de soluções semelhantes ao QueimadaZero.
- Análise do aplicativo **Watch Duty** como uma das referências do benchmark, considerando:
  - Principais funcionalidades;
  - Pontos positivos e negativos;
  - Interface e experiência de uso;
  - Ideias que podem ser aproveitadas ou melhoradas no QueimadaZero.
- Estrutura inicial para o arquivo `docs/personas.md`, que será utilizado para organizar as personas do projeto.

### Alterado

- Atualização do `README.md` para manter as responsabilidades dos integrantes de acordo com a nova atividade.
- Organização da documentação da Atividade 02 dentro da pasta `docs/`.

---

## [0.1.0] - 2026-09-10

Primeira versão da documentação do projeto, referente à **Atividade 01 — Análise do Estudo de Caso**.

### Adicionado

- Criação do repositório e da estrutura inicial de pastas (`docs/`).
- `README.md` com nome do projeto, integrantes, turma, descrição e responsabilidade de cada integrante na atividade.
- `CHANGELOG.md` para registro das alterações do projeto.
- `docs/estudo-de-caso.md` com a análise do estudo de caso, contemplando:
  - Problema, relevância e principal necessidade a ser atendida;
  - Público e usuários (moradores urbanos e rurais, brigadistas voluntários, bombeiros e agentes ambientais, pessoas com doenças respiratórias crônicas);
  - Contexto de uso (ambiente, conectividade, dispositivo, visibilidade, nível de atenção e alertas);
  - Objetivo e proposta de valor;
  - Personalidade, identidade e experiência;
  - Funcionalidades e características já definidas, com a necessidade atendida por cada uma;
  - Restrições e condições do projeto;
  - Pontos de atenção considerados mais importantes para o sucesso do aplicativo.

### Alterado

- Ajustes de organização e de estrutura dos tópicos do `docs/estudo-de-caso.md`.
- Correção do nome de integrante no `README.md`.
