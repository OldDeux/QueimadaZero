# Modelagem do Firestore — QueimadaZero

## Objetivo

O Firestore recebe os relatos de fumaça e oferece ao app os dados necessários para exibir e agrupar ocorrências no mapa. A modelagem da Unidade II limita o acesso às fotos e descrições, impede a criação repetida do mesmo identificador e preserva o horário original dos relatos guardados offline. A fila local é o ponto de entrada do fluxo Offline First, inclusive quando o dispositivo está conectado.

O [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59) integrou o esquema, e o [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75) implementou a escrita pelo app na `main` em `e68f075`, cuja implementação está na árvore de trabalho do merge local. A consulta por área para o agrupamento permanece pendente.

## Tecnologias utilizadas

| Tecnologia | Finalidade no QueimadaZero |
| --- | --- |
| Firebase Authentication | Fornece a sessão anônima exigida para criar relatos pelas regras do PR #59. A suíte usa esse provedor no emulador. |
| Cloud Firestore | Armazena a denúncia e sua projeção para consulta no mapa. |
| Firebase Security Rules | Controlam o acesso do cliente e validam o conteúdo e a escrita em lote. |
| SHA-256 | Gera o identificador com os bytes da foto tratada. As regras repetem o cálculo quando a denúncia inclui foto. |
| Firebase Emulator Suite | Executa Auth e Firestore localmente para testar as regras com dados fictícios. |
| SharedPreferences | Persiste a fila e o registro local dos envios. |

## Estrutura do banco de dados

O Firestore organiza os dados em coleções e documentos NoSQL. Cada relato aceito gera uma denúncia e uma projeção para consulta. Separar os documentos permite liberar a leitura das ocorrências para clientes autenticados sem dar acesso à foto e à descrição.

### `denuncias/{hash}`

| Campo | Tipo Firestore | Obrigatório | Finalidade |
| --- | --- | --- | --- |
| `hash` | String | Sim | Identificador do relato. Tem 64 caracteres hexadecimais minúsculos e coincide com o ID do documento. |
| `localizacao` | GeoPoint | Sim | Latitude e longitude da pessoa que observou a fumaça. Pode estar distante do ponto do incêndio. |
| `registradaEm` | Timestamp | Sim | Horário original do registro. Deve ser igual ou anterior ao horário da operação no servidor. |
| `recebidaEm` | Timestamp | Sim | Horário do recebimento pelo Firestore. As regras exigem igualdade com `request.time`. |
| `descricao` | String | Não | Observação fornecida pela pessoa, limitada a 200 caracteres. |
| `foto` | Bytes | Não | Conteúdo binário da foto tratada. Se presente, contém entre 1 e 512.000 bytes e deve corresponder ao SHA-256 informado. |

### `ocorrencias/{hash}`

| Campo | Tipo Firestore | Obrigatório | Finalidade |
| --- | --- | --- | --- |
| `hash` | String | Sim | Identificador compartilhado com a denúncia. |
| `localizacao` | GeoPoint | Sim | Posição original de quem observou a fumaça, usada no agrupamento. |
| `registradaEm` | Timestamp | Sim | Horário original do relato, usado no agrupamento por proximidade temporal. |

## Diagrama da modelagem do banco

O diagrama representa o lote do PR #59, agora enviado pelo adaptador do PR #75. A primeira tentativa de envio abre a sessão anônima quando ainda não existe uma sessão.

```mermaid
flowchart TD
    App["Aplicativo Flutter"] -->|Solicita sessão anônima| Auth["Firebase Authentication"]
    Auth -->|Fornece a sessão| App
    App -->|Envia um Write Batch autenticado| Firestore["Cloud Firestore"]
    Firestore -->|Mesmo lote| Denuncia["denuncias/{hash}<br/>hash · String<br/>localizacao · GeoPoint<br/>registradaEm · Timestamp<br/>recebidaEm · Timestamp<br/>descricao · String opcional<br/>foto · Bytes opcionais"]
    Firestore -->|Mesmo lote| Ocorrencia["ocorrencias/{hash}<br/>hash · String<br/>localizacao · GeoPoint<br/>registradaEm · Timestamp"]
    Denuncia ---|Relação 1:1 pelo hash| Ocorrencia
```

### Exemplo de documentos

Exemplo fictício sem foto. Os tipos ao lado dos valores indicam como o Firestore os armazena. Em uma gravação real, o cliente deve usar a transformação de timestamp do servidor para obter `recebidaEm`.

```text
denuncias/abababababababababababababababababababababababababababababababab
  hash:         "abababababababababababababababababababababababababababababababab"
  localizacao:  GeoPoint(1.0, 2.0)
  registradaEm: Timestamp(2026-01-01T09:00:00Z)
  recebidaEm:   Timestamp(2026-01-01T12:00:00Z)
  descricao:   "Fumaça vista ao longe"

ocorrencias/abababababababababababababababababababababababababababababababab
  hash:         "abababababababababababababababababababababababababababababababab"
  localizacao:  GeoPoint(1.0, 2.0)
  registradaEm: Timestamp(2026-01-01T09:00:00Z)
```

## Relacionamento entre as coleções

O vínculo lógico é de um para um. Os documentos usam o mesmo ID e são criados em uma operação atômica de escrita em lote. As regras usam `exists` para exigir que o documento correspondente ainda não exista e `getAfter` para comparar o estado esperado após a operação. Em `ocorrencias`, o documento inteiro deve coincidir com a projeção de `hash`, `localizacao` e `registradaEm` da denúncia.

Se faltar um documento, houver campos divergentes ou o cliente tentar recriar um documento já existente, a operação é recusada. Se alguma validação falhar, nenhum dos documentos é gravado.

## Mapeamento das classes Dart para o Firestore

O `DenunciaModel` implementa o mapeamento de escrita de `RelatoPendente` em duas estruturas de dados. Converte coordenadas para `GeoPoint`, horário para `Timestamp`, foto para `Blob` e usa `FieldValue.serverTimestamp()` em `recebidaEm`. A leitura de `ocorrencias` para `RelatoFumaca` também está implementada, no `DenunciaModel.relatoDaOcorrencia`.

### `RelatoPendente` → gravação do lote

| Atributo Dart | Tipo Dart | Campo Firestore | Tipo Firestore | Observação |
| --- | --- | --- | --- | --- |
| `id.valor` | `String` | `hash` e ID dos dois documentos | String | `id` é um `IdentificadorRelato`. |
| `latitude`, `longitude` | `double`, `double` | `localizacao` nos dois documentos | GeoPoint | As duas coordenadas são convertidas para um valor geográfico. |
| `criadoEm` | `DateTime` | `registradaEm` nos dois documentos | Timestamp | Hora em que a pessoa tocou em Enviar. |
| `descricao` | `String?` | `denuncias.descricao` | String | O modelo omite o campo quando o texto está vazio e limita a descrição a 200 caracteres. |
| `foto.bytes` | `Uint8List` | `denuncias.foto` | Bytes | `foto` é uma instância obrigatória de `Foto` na entidade atual. |
| `tentativas` | `int` | — | — | Contador persistido na fila local. |
| — | — | `denuncias.recebidaEm` | Timestamp | Gerado por transformação do servidor no lote. O SDK usa `FieldValue.serverTimestamp()`, e o teste de regras via REST usa `REQUEST_TIME`. |

### `RelatoFumaca` ← leitura de `ocorrencias`

| Atributo Dart | Tipo Dart | Campo Firestore | Tipo Firestore | Observação |
| --- | --- | --- | --- | --- |
| `id` | `String` | `hash` | String | Também coincide com o ID do documento. |
| `latitude`, `longitude` | `double`, `double` | `localizacao` | GeoPoint | As coordenadas são extraídas na leitura. |
| `enviadoEm` | `DateTime` | `registradaEm` | Timestamp | Correspondência proposta. O agrupamento usa esse atributo para ordenar e comparar relatos, e a projeção só inclui o horário do registro. |

### Tipos usados pelo relato e pelo agrupamento

| Classe e atributo Dart | Tipo Dart | Campo Firestore | Tipo Firestore | Observação |
| --- | --- | --- | --- | --- |
| `Foto.bytes` | `Uint8List` | `denuncias.foto` | Bytes | Armazena o JPEG preparado pelo app. |
| `Foto.largura`, `Foto.altura` | `int` | — | — | Dimensões mantidas no app, sem campos separados no Firestore. |
| `Foto.tamanhoBytes` | `int` | — | — | Calculado a partir de `bytes.length`. |
| `IdentificadorRelato.valor` | `String` | `hash` e ID dos dois documentos | String | O construtor `daFoto` calcula o SHA-256 da foto tratada. |
| `GrupoRelatos.latitude`, `GrupoRelatos.longitude` | `double` | — | — | Centro calculado com as posições do grupo. |
| `GrupoRelatos.relatos`, `GrupoRelatos.focoId` | `List<RelatoFumaca>`, `String?` | — | — | Relatos associados e ID do foco do INPE, quando houver. |
| `GrupoRelatos.quantidade`, `GrupoRelatos.ultimoEm` | `int`, `DateTime` | — | — | Derivados da lista ordenada de relatos. |
| `RelatosAgrupados.grupos` | `List<GrupoRelatos>` | — | — | Resultado calculado pelo caso de uso. |
| `RelatosAgrupados.relatosPorFoco`, `RelatosAgrupados.semFoco` | `Map<String, int>`, `List<GrupoRelatos>` | — | — | Contagem por foco e lista de grupos sem foco associado, calculadas no app. |

`GrupoRelatos` e `RelatosAgrupados` não têm coleções próprias. Na Clean Architecture do projeto, os contratos `EnvioRelatosRepository` e `RelatosRepository` trabalham com os tipos Dart do domínio. A camada de dados realiza a conversão para o SDK na escrita e mantém `GeoPoint`, `Timestamp` e o lote fora do domínio. O `RelatosFirebaseRepository` lê as ocorrências das últimas 24 horas e filtra a área no celular.

## Autenticação e controle de acesso

Uma sessão anônima é uma sessão autenticada pelo Firebase com o provedor `anonymous`. Ela tem um UID no Firebase Auth e apresenta um token válido. Uma sessão sem autenticação chega às regras com `request.auth == null`. O UID pode existir na sessão, mas a lista de campos aceitos pelas regras impede seu armazenamento nos documentos de relato. O nome salvo no celular pela tela de entrada é independente dessa sessão.

| Coleção | Sessão do cliente | Criar | Consultar (obter/listar) | Atualizar | Excluir |
| --- | --- | --- | --- | --- | --- |
| `denuncias` | Anônima autenticada | Sim, se o lote e os dados forem válidos | Não | Não | Não |
| `denuncias` | Outro provedor autenticado ou sem sessão | Não | Não | Não | Não |
| `ocorrencias` | Anônima autenticada | Sim, se o lote e os dados forem válidos | Sim | Não | Não |
| `ocorrencias` | Outro provedor autenticado | Não | Sim | Não | Não |
| `ocorrencias` | Sem sessão | Não | Não | Não | Não |

As regras validam a sessão, os campos permitidos, o ID, o formato do hash, a localização, os horários, o limite da descrição e os bytes da foto quando presente. Também validam a projeção completa da ocorrência no mesmo lote. As regras separam a denúncia privada da projeção que o mapa poderá consultar. O adaptador atual consulta apenas uma ocorrência pelo ID na verificação de reenvio. A matriz descreve operações sujeitas às Security Rules. Operações administrativas usam as permissões IAM do projeto.

## Prevenção de duplicidades

O app calcula o SHA-256 dos bytes do JPEG depois do tratamento da imagem. O resultado tem 64 caracteres hexadecimais minúsculos. Localização e horário ficam fora do cálculo, para que mudanças nesses valores não gerem um identificador diferente para os mesmos bytes. A fila e o registro local de envios também são consultados antes de enfileirar.

No Firestore, as regras exigem que o ID seja o hash. Quando há foto, calculam o SHA-256 dos bytes recebidos e comparam o resultado com esse hash. Sem foto, as regras verificam o formato, a igualdade com o ID e as demais condições de criação do lote. Elas não têm bytes para recalcular o hash nesse caso.

Uma segunda gravação para o mesmo ID é recusada. O hash detecta repetição dos bytes tratados e permite conferir a consistência da foto recebida. Ele não comprova a veracidade do relato. Fotos diferentes da mesma fumaça podem gerar IDs distintos. O agrupamento da #24 reúne relatos pela proximidade espacial e temporal, inclusive quando as fotos são diferentes.

## Funcionamento offline

Ao tocar em Enviar, a pessoa já precisa ter uma foto tratada e uma posição. `EnfileirarRelato` calcula o identificador e guarda a foto, a posição, a descrição e o horário. Todo relato aceito passa pela fila persistente. A UI pode iniciar uma tentativa na hora, e o enviador volta a tentar com o retorno da conexão, a cada dois minutos enquanto ativo ou por ação manual. O processamento começa pelo relato mais antigo.

```mermaid
flowchart TD
    A["Registrar o relato e obter a localização"] --> B["Tratar a foto"]
    B --> C{"Foto válida?"}
    C -->|Não| D["Exibir falha de imagem"]
    C -->|Sim| E["Calcular o hash e verificar duplicidade local"]
    E --> F["Persistir o relato aceito na fila local"]
    F --> G{"Tem conexão?"}
    G -->|Não| H["Manter na fila e aguardar nova tentativa"]
    H --> G
    G -->|Sim| I{"Qual modo está ativo?"}
    I -->|Demonstração| K["Simular o envio"]
    I -->|Envio real na main| L["Autenticar e enviar o lote ao Firestore"]
    K --> M{"Envio confirmado?"}
    L --> M
    M -->|Sim| N["Registrar o envio e remover da fila"]
    M -->|Não| O["Incrementar tentativas e manter o relato"]
    O -->|Falha de rede| H
    O -->|Outra falha| P["Prosseguir com os demais relatos"]
```

O caso de uso também remove da fila um item que já consta no registro local de envios. Se a seleção da foto ou a persistência local falhar, o fluxo informa a falha antes do envio. Na `main`, o modo normal usa `EnvioRelatosFirebaseRepository`, com o cache persistente do Firestore desligado para que a fila local controle as tentativas. O envio e a consulta individual têm timeout de 20 segundos. Quando o lote é recusado por permissão, o repositório consulta `ocorrencias/{hash}` no servidor. Se encontrar a ocorrência, trata o reenvio como confirmado. Outras recusas e falhas mantêm o item na fila.

`registradaEm` preserva `criadoEm`, inclusive quando o relato espera várias horas ou dias por conexão. `recebidaEm` registra o momento em que o servidor aceita o lote. Essa separação permite ordenar o agrupamento pelo momento do registro sem perder o horário de recebimento.

## Armazenamento das imagens

O PR #59 usa o campo `foto` do Firestore para manter a entrega no plano Spark sem depender de um bucket do Firebase Storage. O lote guarda a foto e os outros dados junto da projeção, sem uma segunda operação de upload. A foto ocupa espaço no documento e no armazenamento do banco. Essa abordagem exige um teto de tamanho e restringe a leitura da imagem às operações administrativas. A configuração de índices desativa a indexação de `denuncias.foto`.

| Camada | Tratamento e validação |
| --- | --- |
| Flutter | Aplica a orientação, remove EXIF, limita a dimensão, comprime em JPEG e reduz a imagem até caber em 500 KiB. Calcula o hash sobre os bytes finais. O formulário atual exige foto e localização. |
| Firestore | Aceita foto opcional. Quando presente, exige tipo Bytes, tamanho entre 1 e 500 KiB e hash igual ao SHA-256 dos bytes recebidos. As regras não analisam o formato JPEG nem a presença de EXIF. |

## Validação e testes

A suíte do PR #59 contém 13 testes em Node.js. O comando abaixo é o registrado no README daquele PR e deve ser executado na raiz de um checkout que contenha `firebase.json`, as regras, os índices e o script. Os emuladores de Auth e Firestore usam as portas 9099 e 8080 e o projeto fictício `demo-queimadazero`.

```bash
firebase emulators:exec --only auth,firestore --project demo-queimadazero "node --test scripts/test-firestore-rules.mjs"
```

| Grupo | Cenários cobertos |
| --- | --- |
| Criação, leitura e reenvio | Cria os dois documentos, verifica os campos projetados, permite obter e listar ocorrências com a sessão de teste, recusa obter ocorrência sem sessão, recusa ler a denúncia pelo cliente e rejeita reenvio. |
| Sessão e identidade do documento | Recusa envio sem sessão, hash inválido, UID no documento e ID diferente do hash. |
| Lote e projeção | Recusa as duas escritas isoladamente e rejeita divergência nos dados ou inclusão da foto em `ocorrencias`. |
| Horários e descrição | Recusa registro futuro, um horário de recebimento arbitrário informado pelo cliente e descrição acima do limite. O primeiro teste usa 200 caracteres. |
| Foto | Uma leitura administrativa de teste verifica a preservação dos bytes no limite de 500 KiB. Outros testes recusam hash de outra foto, excesso de tamanho, foto vazia e foto enviada como texto. |

O PR #75 também acrescentou [testes Flutter do modelo de escrita, do repositório e da fila](../app/test/features/denuncia/data/envio_firebase_test.dart). Esses testes são separados da suíte de regras.

## Situação da implementação e limitações

| Área | Estado verificado em 02/12/2026 |
| --- | --- |
| Firebase Android e Web (#8) | O PR #59 foi integrado. Adiciona Firebase Core no Android e na Web, Google Services no Android, configuração das regras, índices e emuladores, e SDK nativo de FCM no Android. |
| Autenticação e integração (#26) | Na `main`, o PR #75 abre sessão anônima no envio e grava os dois documentos em lote. A tela de entrada continua guardando o nome localmente. A consulta individual a `ocorrencias` só verifica reenvio. |
| Conversão Dart e Firestore (#26) | O modelo de escrita e o repositório de envio estão conectados na `main`. A consulta por área e a conversão para `RelatoFumaca` ainda não foram ligadas. |
| Foto (#27) | O formulário e `RelatoPendente` exigem foto. As regras aceitam lote sem foto, com verificação do formato do hash. |
| Notificações regionais (#22) | O PR #59 inclui o SDK nativo de FCM. Inscrição regional, renovação de token e recebimento de alertas regionais ainda dependem da #22. |

A descrição da #26 ainda cita Firebase Storage. O contrato revisado no PR #59 usa `denuncias.foto` no Firestore, com a opção de imagem limitada a 500 KiB.

## Referências internas

- Domínio: [RelatoPendente](../app/lib/features/denuncia/domain/entities/relato_pendente.dart), [RelatoFumaca, GrupoRelatos e RelatosAgrupados](../app/lib/features/denuncia/domain/entities/relato_fumaca.dart), [Foto](../app/lib/features/denuncia/domain/entities/foto.dart) e [IdentificadorRelato](../app/lib/features/denuncia/domain/entities/identificador_relato.dart).
- Camada de dados e integração: [processamento de imagem](../app/lib/features/denuncia/data/datasources/processador_imagem_datasource.dart), [persistência da fila](../app/lib/features/denuncia/data/datasources/fila_relatos_local_datasource.dart), [contrato de envio](../app/lib/features/denuncia/domain/repositories/fila_relatos_repository.dart), [contrato de leitura](../app/lib/features/denuncia/domain/repositories/relatos_repository.dart), [providers da fila](../app/lib/features/denuncia/presentation/providers/fila_relatos_providers.dart) e [provider de relatos](../app/lib/features/denuncia/presentation/providers/relatos_providers.dart).
- Fluxos e arquitetura: [Clean Architecture](arquitetura.md), [foto e hash](foto-relato.md), [fila offline](fila-relatos.md) e [agrupamento](agrupamento-relatos.md).
- Arquivos da base Firebase integrados pelo PR #59: [regras](https://github.com/OldDeux/QueimadaZero/blob/407b1f01b979289548e70af4484a816c020cde67/firestore.rules), [índices](https://github.com/OldDeux/QueimadaZero/blob/407b1f01b979289548e70af4484a816c020cde67/firestore.indexes.json), [configuração e emuladores](https://github.com/OldDeux/QueimadaZero/blob/407b1f01b979289548e70af4484a816c020cde67/firebase.json) e [suíte de regras](https://github.com/OldDeux/QueimadaZero/blob/407b1f01b979289548e70af4484a816c020cde67/scripts/test-firestore-rules.mjs).
- Implementação da escrita na `main`: [envio anônimo](envio-anonimo.md), [modelo](../app/lib/features/denuncia/data/models/denuncia_model.dart) e [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75).
- Acompanhamento: [#8 — Configuração do Firebase](https://github.com/OldDeux/QueimadaZero/issues/8), [#22 — FCM regional](https://github.com/OldDeux/QueimadaZero/issues/22), [#24 — Agrupamento de relatos](https://github.com/OldDeux/QueimadaZero/issues/24), [#26 — Envio ao Firebase](https://github.com/OldDeux/QueimadaZero/issues/26), [#27 — Compressão e remoção de EXIF](https://github.com/OldDeux/QueimadaZero/issues/27), [#28 — Prevenção de duplicidades](https://github.com/OldDeux/QueimadaZero/issues/28), [#29 — Fila offline](https://github.com/OldDeux/QueimadaZero/issues/29) e [PR #59 — Base do Firebase](https://github.com/OldDeux/QueimadaZero/pull/59).
