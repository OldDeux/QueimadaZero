# Diagrama de Classes — QueimadaZero

## Objetivo

Os diagramas mostram os modelos de domínio do QueimadaZero e os casos de uso que aplicam as regras de negócio. A referência é o código integrado da Unidade II, incluindo os PRs #73, #74 e #75. A organização segue as features da Clean Architecture e destaca as relações necessárias para entender o app.

## Organização do domínio

| Feature | Responsabilidade | Principais classes | Código-fonte |
| --- | --- | --- | --- |
| Focos | Buscar focos do INPE, classificar prioridade e estimar o deslocamento da fumaça a partir do vento e dos dados salvos. | `AreaBusca`, `Foco`, `FocosAtivos`, `Vento`, `PrioridadeFoco`, `FumacaEstimada` | [focos/domain](../app/lib/features/focos/domain) |
| Denúncias | Preparar fotos, identificar duplicatas, guardar relatos offline e agrupar relatos de uma mesma ocorrência. | `Foto`, `IdentificadorRelato`, `RelatoPendente`, `RelatoFumaca`, `GrupoRelatos`, `RelatosAgrupados` | [denuncia/domain](../app/lib/features/denuncia/domain) |
| Alertas | Gerar alertas locais de proximidade, ordenar os novos alertas e manter o histórico e as preferências. | `AlertaProximidade`, `PreferenciasAlerta`, `VerificarProximidade` | [alertas/domain](../app/lib/features/alertas/domain) |
| Localização | Controlar o rastreamento e fornecer posições do GPS para as features que as consomem. | `Posicao`, `PermissaoLocalizacao`, `AcompanharPosicao` | [localizacao/domain](../app/lib/features/localizacao/domain) |
| Usuário | Validar o nome de entrada e mantê-lo no celular. | `Usuario`, `Entrar`, `BuscarUsuario`, `Sair` | [usuario/domain](../app/lib/features/usuario/domain) |
| Dicas | Fornecer orientações de proteção respiratória, incluindo dicas para grupos de risco. | `Dica`, `ListarDicas`, `DicasRepository` | [dicas/domain](../app/lib/features/dicas/domain) |
| Qualidade do ar | Consultar AQI e PM2,5 para o card da Home e usar a última medição salva da região se a API falhar. | `QualidadeAr`, `NivelQualidadeAr`, `BuscarQualidadeAr`, `QualidadeArRepository` | [qualidade_ar/domain](../app/lib/features/qualidade_ar/domain) |

## Diagrama geral de classes

```mermaid
classDiagram
    direction LR
    class Foco {
        +String id
        +double latitude
        +double longitude
        +NivelRisco risco
    }
    class NivelRisco {
        <<enumeration>>
        desconhecido
        baixo
        moderado
        alto
        critico
    }
    class FocosAtivos {
        +List~Foco~ focos
        +DateTime atualizadoEm
        +bool doCache
        +Vento? vento
    }
    class Vento {
        +double velocidadeKmh
        +double direcaoGraus
        +double rumoDaFumaca
    }
    class RelatoPendente {
        +IdentificadorRelato id
        +Foto foto
        +DateTime criadoEm
        +int tentativas
        +comMaisUmaTentativa() RelatoPendente
    }
    class Foto {
        +Uint8List bytes
        +int tamanhoBytes
    }
    class IdentificadorRelato {
        +String valor
        +daFoto(Foto foto) IdentificadorRelato
    }
    class GrupoRelatos {
        +List~RelatoFumaca~ relatos
        +String? focoId
        +int quantidade
    }
    class RelatoFumaca {
        +String id
        +double latitude
        +double longitude
        +DateTime enviadoEm
    }
    class Posicao {
        +double latitude
        +double longitude
        +DateTime horario
    }
    class QualidadeAr {
        +int indice
        +double pm25
        +bool doCache
        +NivelQualidadeAr nivel
    }
    class BuscarQualidadeAr {
        +call(Posicao posicao) Future~Result~QualidadeAr~~
    }
    class VerificarProximidade {
        +call(VerificarProximidadeParams params) Future~Result~List~AlertaProximidade~~~
    }
    class AlertaProximidade {
        +String focoId
        +double distanciaKm
        +bool fumacaEstimada
        +bool visto
    }
    class Usuario {
        +String nome
        +validarNome(String nome) String?$
    }
    class Dica {
        +String titulo
        +bool grupoDeRisco
    }
    FocosAtivos --> "0..*" Foco : focos
    FocosAtivos --> "0..1" Vento : vento
    Foco --> NivelRisco : risco
    RelatoPendente --> "1" Foto : foto
    RelatoPendente --> "1" IdentificadorRelato : id
    GrupoRelatos --> "1..*" RelatoFumaca : relatos gerados
    GrupoRelatos ..> Foco : correspondência por focoId
    VerificarProximidade ..> Posicao : usa via parâmetros
    VerificarProximidade ..> Foco : examina via parâmetros
    VerificarProximidade ..> AlertaProximidade : gera
    BuscarQualidadeAr ..> Posicao : recebe
    BuscarQualidadeAr ..> QualidadeAr : retorna
```

## Diagramas específicos por domínio

### Denúncias, fotos, fila e agrupamento

`RelatoPendente` representa o item guardado no aparelho. `RelatoFumaca` contém os dados usados pelo agrupamento. Cada grupo produzido pelo caso de uso tem pelo menos um relato e pode guardar o ID de um foco do INPE.

```mermaid
classDiagram
    direction LR
    class RelatoPendente {
        +IdentificadorRelato id
        +Foto foto
        +double latitude
        +double longitude
        +DateTime criadoEm
        +String? descricao
        +int tentativas
        +comMaisUmaTentativa() RelatoPendente
    }
    class Foto {
        +Uint8List bytes
        +int largura
        +int altura
        +int tamanhoBytes
    }
    class IdentificadorRelato {
        +String valor
        +daFoto(Foto foto) IdentificadorRelato
    }
    class OrigemFoto {
        <<enumeration>>
        camera
        galeria
    }
    class CapturarFoto {
        +call(OrigemFoto origem) Future~Result~Foto?~~
    }
    class FilaRelatosRepository {
        <<interface>>
        +listar() Future~Result~List~RelatoPendente~~~
        +salvar(RelatoPendente relato) Future~Result~void~~
        +remover(IdentificadorRelato id) Future~Result~void~~
    }
    class RelatoFumaca {
        +String id
        +double latitude
        +double longitude
        +DateTime enviadoEm
    }
    class GrupoRelatos {
        +double latitude
        +double longitude
        +List~RelatoFumaca~ relatos
        +String? focoId
        +int quantidade
        +DateTime ultimoEm
    }
    class RelatosAgrupados {
        +List~GrupoRelatos~ grupos
        +Map relatosPorFoco
        +List~GrupoRelatos~ semFoco
    }
    class Foco {
        +String id
    }
    CapturarFoto ..> OrigemFoto : recebe
    CapturarFoto ..> Foto : retorna quando selecionada
    RelatoPendente --> "1" Foto : foto
    RelatoPendente --> "1" IdentificadorRelato : id
    IdentificadorRelato ..> Foto : calcula o hash dos bytes
    FilaRelatosRepository ..> RelatoPendente : persiste e lista
    RelatosAgrupados --> "0..*" GrupoRelatos : grupos
    GrupoRelatos --> "1..*" RelatoFumaca : relatos gerados
    GrupoRelatos ..> Foco : guarda apenas focoId opcional
```

`CapturarFoto` coordena a obtenção e o preparo por meio de repositórios. O processamento da camada de dados aplica a orientação, remove EXIF e comprime o JPEG até 500 KiB. `IdentificadorRelato.daFoto` é uma factory que calcula o SHA-256 dos bytes tratados. `EnfileirarRelato` consulta a fila e o histórico local antes de salvar um novo item. `EnviarFila` remove itens confirmados e usa `comMaisUmaTentativa()` nas falhas. `tamanhoBytes`, `quantidade`, `ultimoEm`, `relatosPorFoco` e `semFoco` são getters. O tipo completo de `relatosPorFoco` é `Map<String, int>`.

Desde o [PR #71](https://github.com/OldDeux/QueimadaZero/pull/71), a tela só permite enfileirar quando a pessoa confirma a posição exibida. A confirmação mantém as coordenadas escolhidas mesmo que o GPS forneça uma nova posição. Se o rastreamento for desligado, o GPS falhar ou a pessoa pedir outra leitura, a tela exige nova confirmação. O domínio continua recebendo latitude e longitude da posição confirmada, sem guardar uma referência a `Posicao`.

`AgruparRelatos` combina posições de quem relatou e horários, vincula o grupo ao foco próximo quando houver correspondência e pode produzir vários grupos para um mesmo foco. A prevenção de duplicidade usa o hash da foto. O agrupamento pode reunir relatos com fotos diferentes.

Código: [RelatoPendente](../app/lib/features/denuncia/domain/entities/relato_pendente.dart), [Foto](../app/lib/features/denuncia/domain/entities/foto.dart), [IdentificadorRelato](../app/lib/features/denuncia/domain/entities/identificador_relato.dart), [OrigemFoto](../app/lib/features/denuncia/domain/entities/origem_foto.dart), [CapturarFoto](../app/lib/features/denuncia/domain/usecases/capturar_foto.dart), [processador de imagem](../app/lib/features/denuncia/data/datasources/processador_imagem_datasource.dart), [contratos da fila](../app/lib/features/denuncia/domain/repositories/fila_relatos_repository.dart), [casos de uso da fila](../app/lib/features/denuncia/domain/usecases/fila_relatos.dart), [modelos do agrupamento](../app/lib/features/denuncia/domain/entities/relato_fumaca.dart) e [AgruparRelatos](../app/lib/features/denuncia/domain/usecases/agrupar_relatos.dart).

### Focos, prioridade e fumaça estimada

Uma busca devolve focos, horário de atualização e vento opcional. A classificação usa o contexto disponível. A estimativa usa o vento armazenado com os focos quando o resultado vem do cache.

```mermaid
classDiagram
    direction LR
    class AreaBusca {
        +double latitude
        +double longitude
        +double raioKm
    }
    class ListarFocosAtivos {
        +call(AreaBusca area) Future~Result~FocosAtivos~~
    }
    class FocosAtivos {
        +List~Foco~ focos
        +DateTime atualizadoEm
        +bool doCache
        +Vento? vento
    }
    class Foco {
        +String id
        +double latitude
        +double longitude
        +NivelRisco risco
        +DateTime detectadoEm
        +String? local
        +OcupacaoSolo ocupacao
    }
    class OcupacaoSolo {
        <<enumeration>>
        desconhecida
        vegetacaoNativa
        rural
        urbana
    }
    class Vento {
        +double velocidadeKmh
        +double direcaoGraus
        +double rumoDaFumaca
        +String origem
    }
    class ContextoPrioridade {
        +double distanciaKm
        +int? indiceQualidadeAr
        +int? denuncias
    }
    class ClassificarPrioridade {
        <<abstract>>
        +classificar(Foco foco, ContextoPrioridade contexto) PrioridadeFoco$
    }
    class PrioridadeFoco {
        +NivelPrioridade nivel
        +double pontuacao
    }
    class NivelPrioridade {
        <<enumeration>>
        baixa
        media
        alta
    }
    class EstimarFumaca {
        <<abstract>>
        +estimar(FocosAtivos ativos, DateTime agora) Map$
    }
    class FumacaEstimada {
        +Foco foco
        +double latitude
        +double longitude
        +double deslocamentoKm
        +distanciaAte(double latitude, double longitude) double
    }
    ListarFocosAtivos ..> AreaBusca : recebe
    ListarFocosAtivos ..> FocosAtivos : retorna
    FocosAtivos --> "0..*" Foco : focos
    FocosAtivos --> "0..1" Vento : vento da busca
    Foco --> OcupacaoSolo : ocupacao
    ClassificarPrioridade ..> Foco : avalia
    ClassificarPrioridade ..> ContextoPrioridade : recebe
    ClassificarPrioridade ..> PrioridadeFoco : retorna
    PrioridadeFoco --> NivelPrioridade : nivel
    EstimarFumaca ..> FocosAtivos : usa o cache
    EstimarFumaca ..> FumacaEstimada : calcula por id
    FumacaEstimada --> "1" Foco : foco
```

A factory `AreaBusca.emVoltaDe(double latitude, double longitude, {double raioKm})` arredonda as coordenadas e reaproveita áreas de busca próximas. `ClassificarPrioridade` calcula uma média ponderada dos fatores conhecidos e redistribui o peso dos fatores ausentes. Usa ocupação do solo como sinal de presença humana. No PR #74, `indiceQualidadeArProvider` usa o índice do mesmo provider do card. Quando o dado não está disponível, a classificação redistribui o peso.

`rumoDaFumaca` e `origem` são getters de `Vento`. `EstimarFumaca.estimar` retorna `Map<String, FumacaEstimada>`, com o ID do foco como chave. Com dados atualizados, sem vento válido ou sem tempo decorrido, o resultado fica vazio. O deslocamento calculado usa até seis horas e é limitado a 30 km.

Código: [AreaBusca](../app/lib/features/focos/domain/entities/area_busca.dart), [ListarFocosAtivos](../app/lib/features/focos/domain/usecases/listar_focos_ativos.dart), [Foco e enums](../app/lib/features/focos/domain/entities/foco.dart), [FocosAtivos](../app/lib/features/focos/domain/entities/focos_ativos.dart), [Vento](../app/lib/features/focos/domain/entities/vento.dart), [PrioridadeFoco](../app/lib/features/focos/domain/entities/prioridade_foco.dart), [ClassificarPrioridade](../app/lib/features/focos/domain/usecases/classificar_prioridade.dart), [EstimarFumaca](../app/lib/features/focos/domain/usecases/estimar_fumaca.dart) e [providers de focos](../app/lib/features/focos/presentation/providers/focos_providers.dart).

### Localização e alertas de proximidade

O fluxo de posições respeita o estado do rastreamento. A verificação de proximidade recebe uma posição e os focos da busca, com estimativas de fumaça quando disponíveis.

```mermaid
classDiagram
    direction LR
    class LocalizacaoRepository {
        <<interface>>
        +rastreamentoAtivado() Future~Result~bool~~
        +salvarRastreamento(bool ativado) Future~Result~void~~
        +pedirPermissao() Future~Result~PermissaoLocalizacao~~
        +acompanharPosicao() Stream~Result~Posicao~~
        +abrirAjustes(PermissaoLocalizacao motivo) Future~bool~
    }
    class PermissaoLocalizacao {
        <<enumeration>>
        concedida
        negada
        negadaParaSempre
        gpsDesligado
        +bool permitida
    }
    class AcompanharPosicao {
        +call() Stream~Result~Posicao~~
    }
    class Posicao {
        +double latitude
        +double longitude
        +double precisaoMetros
        +DateTime horario
    }
    class VerificarProximidade {
        +call(VerificarProximidadeParams params) Future~Result~List~AlertaProximidade~~~
    }
    class VerificarProximidadeParams {
        +Posicao posicao
        +List~Foco~ focos
        +double raioKm
        +Map fumaca
    }
    class Foco {
        +String id
    }
    class AlertaProximidade {
        +String focoId
        +double distanciaKm
        +NivelRisco risco
        +DateTime recebidoEm
        +String? local
        +NivelPrioridade? prioridade
        +bool visto
        +bool fumacaEstimada
        +copyWith(bool? visto) AlertaProximidade
    }
    class PreferenciasAlerta {
        +bool som
        +bool vibracao
        +copyWith(bool? som, bool? vibracao) PreferenciasAlerta
    }
    AcompanharPosicao --> "1" LocalizacaoRepository : delega ao contrato
    LocalizacaoRepository ..> PermissaoLocalizacao : consulta
    LocalizacaoRepository ..> Posicao : fornece
    VerificarProximidade ..> VerificarProximidadeParams : recebe
    VerificarProximidadeParams --> "1" Posicao : posicao
    VerificarProximidadeParams --> "0..*" Foco : focos
    VerificarProximidade ..> AlertaProximidade : gera
    AlertaProximidade ..> Foco : guarda apenas focoId
```

`AtivarRastreamento` grava a preferência após obter a permissão. `DesativarRastreamento` grava a preferência desligada. `permitida` é um getter de `PermissaoLocalizacao`. `VerificarProximidadeParams.fumaca` tem tipo `Map<String, FumacaEstimada>`. O caso de uso calcula a distância ao foco ou ao trecho de fumaça estimada, cruza os IDs com o histórico e ordena os alertas novos por prioridade, com desempate pela distância. O raio padrão é de 10 km. `PreferenciasAlerta` guarda escolhas de som e vibração de forma independente de cada alerta.

Código: [Posicao](../app/lib/features/localizacao/domain/entities/posicao.dart), [PermissaoLocalizacao](../app/lib/features/localizacao/domain/entities/permissao_localizacao.dart), [LocalizacaoRepository](../app/lib/features/localizacao/domain/repositories/localizacao_repository.dart), [AcompanharPosicao](../app/lib/features/localizacao/domain/usecases/acompanhar_posicao.dart), [ativar](../app/lib/features/localizacao/domain/usecases/ativar_rastreamento.dart) e [desativar rastreamento](../app/lib/features/localizacao/domain/usecases/desativar_rastreamento.dart), [AlertaProximidade](../app/lib/features/alertas/domain/entities/alerta_proximidade.dart), [PreferenciasAlerta](../app/lib/features/alertas/domain/entities/preferencias_alerta.dart) e [VerificarProximidade](../app/lib/features/alertas/domain/usecases/verificar_proximidade.dart).

### Qualidade do ar

O card da Home usa `BuscarQualidadeAr` para consultar a medição na posição fornecida pela feature de localização. O domínio recebe `Posicao` como parâmetro, e a entidade `QualidadeAr` guarda a medição e indica se ela veio do cache.

```mermaid
classDiagram
    direction LR
    class Posicao {
        +double latitude
        +double longitude
    }
    class BuscarQualidadeAr {
        +call(Posicao posicao) Future~Result~QualidadeAr~~
    }
    class QualidadeArRepository {
        <<interface>>
        +buscarAtual(Posicao posicao) Future~Result~QualidadeAr~~
    }
    class QualidadeAr {
        +int indice
        +double pm25
        +DateTime atualizadoEm
        +bool doCache
        +NivelQualidadeAr nivel
    }
    class NivelQualidadeAr {
        <<enumeration>>
        boa
        moderada
        ruim
        muitoRuim
        pessima
        +String rotulo
        +String orientacao
        +List~String~ cuidados
        +doIndice(int indice) NivelQualidadeAr$
    }
    BuscarQualidadeAr --> "1" QualidadeArRepository : delega a busca
    BuscarQualidadeAr ..> Posicao : recebe
    QualidadeArRepository ..> Posicao : consulta na posição
    QualidadeArRepository ..> QualidadeAr : retorna
    QualidadeAr ..> NivelQualidadeAr : calcula o getter nivel
```

`nivel` é um getter calculado com `NivelQualidadeAr.doIndice`. O índice US AQI é convertido para as cinco faixas do app, com limites superiores de 50, 100, 150 e 200 para as quatro primeiras. `pm25` é a concentração de partículas finas em µg/m³. `atualizadoEm` registra a hora da medição em UTC, inclusive com `doCache` ativo.

O provider usa o GPS quando disponível e Aracaju na ausência de posição. A implementação do repositório busca na Open-Meteo, salva a última medição no dispositivo e, se a consulta falhar, aceita o dado salvo quando ele foi medido a até 20 km da posição solicitada. O PR #74 compartilha o provider entre Home e aba dedicada, atualiza a consulta a cada cinco minutos e liga o AQI à classificação. O enum reúne as orientações e a lista de cuidados por faixa. O cache completo, com leitura local antes da rede, está na #18.

Código: [QualidadeAr e NivelQualidadeAr](../app/lib/features/qualidade_ar/domain/entities/qualidade_ar.dart), [QualidadeArRepository](../app/lib/features/qualidade_ar/domain/repositories/qualidade_ar_repository.dart), [BuscarQualidadeAr](../app/lib/features/qualidade_ar/domain/usecases/buscar_qualidade_ar.dart), [implementação do repositório](../app/lib/features/qualidade_ar/data/repositories/qualidade_ar_repository_impl.dart) e [providers de qualidade do ar](../app/lib/features/qualidade_ar/presentation/providers/qualidade_ar_providers.dart).

### Usuário local

O perfil da tela de entrada contém apenas um nome. A entidade valida e normaliza o texto, e os casos de uso delegam a persistência ao contrato local.

```mermaid
classDiagram
    direction LR
    class Usuario {
        +String nome
        +limparNome(String texto) String$
        +validarNome(String nome) String?$
    }
    class UsuarioRepository {
        <<interface>>
        +buscar() Future~Result~Usuario?~~
        +salvar(Usuario usuario) Future~Result~void~~
        +apagar() Future~Result~void~~
    }
    class Entrar {
        +call(String nome) Future~Result~Usuario~~
    }
    class BuscarUsuario {
        +call(NoParams params) Future~Result~Usuario?~~
    }
    class Sair {
        +call(NoParams params) Future~Result~void~~
    }
    Entrar --> "1" UsuarioRepository : salva
    BuscarUsuario --> "1" UsuarioRepository : consulta
    Sair --> "1" UsuarioRepository : apaga
    UsuarioRepository ..> Usuario : persiste e retorna
```

`Usuario.validarNome` verifica se o nome limpo tem entre 2 e 40 caracteres e contém letras. `Sair` remove o perfil local. O modelo não tem vínculo de objeto ou de ID com os relatos.

Código: [Usuario](../app/lib/features/usuario/domain/entities/usuario.dart), [UsuarioRepository](../app/lib/features/usuario/domain/repositories/usuario_repository.dart), [Entrar](../app/lib/features/usuario/domain/usecases/entrar.dart), [BuscarUsuario](../app/lib/features/usuario/domain/usecases/buscar_usuario.dart) e [Sair](../app/lib/features/usuario/domain/usecases/sair.dart).

### Dicas respiratórias

`Dica` é um conteúdo consultado pelo app. O campo `grupoDeRisco` identifica orientações destinadas a quem tem condições respiratórias.

```mermaid
classDiagram
    direction LR
    class Dica {
        +String titulo
        +String descricao
        +bool grupoDeRisco
    }
    class ListarDicas {
        +call(NoParams params) Future~Result~List~Dica~~~
    }
    class DicasRepository {
        <<interface>>
        +listarDicas() Future~Result~List~Dica~~~
    }
    ListarDicas --> "1" DicasRepository : delega a consulta
    DicasRepository ..> Dica : retorna na lista
```

Código: [Dica](../app/lib/features/dicas/domain/entities/dica.dart), [ListarDicas](../app/lib/features/dicas/domain/usecases/listar_dicas.dart) e [DicasRepository](../app/lib/features/dicas/domain/repositories/dicas_repository.dart).

## Relacionamentos UML

- **Associação (`-->`)** indica um campo ou uma referência mantida. Por exemplo, cada `RelatoPendente` guarda uma `Foto`, e `FocosAtivos` pode guardar de zero a muitos focos.
- **Dependência (`..>`)** indica uso em uma operação, tipo de parâmetro, resultado, ou correspondência lógica por ID, conforme o rótulo da seta. `GrupoRelatos` e `AlertaProximidade` mantêm `focoId`. `FumacaEstimada` mantém uma referência `Foco`.
- **Multiplicidade** aparece quando o tipo ou o caso de uso estabelece a quantidade. O `1..*` de `GrupoRelatos.relatos` descreve a saída de `AgruparRelatos`, que cria um grupo a partir de um primeiro relato. O construtor da classe aceita uma lista sem validar seu tamanho.
- **Agregação e composição** foram omitidas porque a presença de um campo ou de uma lista não estabelece, por si só, propriedade exclusiva ou ciclo de vida compartilhado. Os diagramas também omitem a realização do contrato genérico `UseCase` pelos casos de uso, para manter o foco nas relações de negócio.

`?` indica nulabilidade e `$` marca métodos estáticos na notação Mermaid. As assinaturas de `copyWith` omitem as chaves dos parâmetros nomeados opcionais. As factories, os getters e os argumentos múltiplos de `Map` são detalhados no texto junto ao diagrama.

## Regras de negócio representadas

| Regra | Onde é aplicada |
| --- | --- |
| Preparar a foto e identificar duplicatas pelos bytes tratados | `CapturarFoto` coordena o fluxo. A camada de dados orienta, limpa EXIF e comprime. `IdentificadorRelato` calcula o hash, e `EnfileirarRelato` confere o registro local. |
| Persistir offline, contar tentativas e retirar itens confirmados | `EnfileirarRelato`, `EnviarFila`, `RelatoPendente.comMaisUmaTentativa()` e `FilaRelatosRepository`. O PR #75 liga a fila ao repositório Firebase. |
| Agrupar relatos sobre o mesmo evento | `AgruparRelatos` combina proximidade espacial e temporal, e produz `RelatosAgrupados` com as contagens usadas na prioridade. |
| Consultar qualidade do ar e oferecer uma medição de reserva | `BuscarQualidadeAr` delega ao repositório. `QualidadeAr` calcula a faixa pelo índice e informa a origem em cache. |
| Classificar focos | `ClassificarPrioridade` considera distância, risco, ocupação, número de denúncias e AQI quando houver valor. |
| Estimar fumaça com os últimos dados disponíveis | `EstimarFumaca` usa `FocosAtivos` salvo e `Vento` para projetar o trecho de fumaça. |
| Controlar rastreamento, calcular proximidade e evitar alertas repetidos | Os casos de uso de localização controlam a disponibilidade da posição. `VerificarProximidade` calcula a distância e consulta o histórico pelo ID. |

## Relação com a Clean Architecture

**Domain** reúne entidades, contratos e casos de uso. **Data** implementa contratos e converte dados do INPE, da Open-Meteo e da persistência local. **Presentation** fornece as telas e liga as implementações aos casos de uso com Riverpod. As fronteiras permitem, por exemplo, ligar um repositório remoto de relatos aos contratos existentes sem transportar os tipos do SDK para as entidades.

[Arquitetura](arquitetura.md) descreve a organização atual, incluindo localização, configurações e usuário. [Requisitos](requisitos.md) acompanha a implementação e suas limitações. A Home e a aba de qualidade do ar compartilham a consulta de AQI, que também alimenta a prioridade dos focos. A tela de alertas consulta o histórico local. [Provider de AQI](../app/lib/features/qualidade_ar/presentation/providers/qualidade_ar_providers.dart) · [Tela de alertas](../app/lib/features/alertas/presentation/pages/alertas_page.dart)

## Relação com o Firestore

`RelatoPendente` fornece os dados de escrita de `denuncias` e da projeção `ocorrencias`. `Foto` fornece os bytes, e `IdentificadorRelato`, o hash que identifica os dois documentos. `tentativas` e o perfil `Usuario` ficam no dispositivo, e os grupos são resultados calculados. O adaptador de envio já grava o lote com sessão anônima e consulta a ocorrência pelo hash quando precisa verificar um reenvio. A consulta de ocorrências por área e a conversão para `RelatoFumaca` ainda precisam ser ligadas ao agrupamento. [Modelo de escrita](../app/lib/features/denuncia/data/models/denuncia_model.dart) · [Fonte remota de envio](../app/lib/features/denuncia/data/datasources/denuncia_remote_datasource.dart) · [Provider de relatos](../app/lib/features/denuncia/presentation/providers/relatos_providers.dart)

O [documento de modelagem do Firestore](modelagem-firestore.md) detalha a escrita em lote e os tipos do SDK. O esquema e as regras estão no [PR #59](https://github.com/OldDeux/QueimadaZero/pull/59).

## Referências internas

- [Arquitetura](arquitetura.md) e [requisitos](requisitos.md).
- [Foto do relato](foto-relato.md), [fila offline](fila-relatos.md) e [agrupamento](agrupamento-relatos.md).
- [Focos](focos.md), [prioridade](prioridade-focos.md) e [fumaça estimada](fumaca-vento.md).
- [Localização](localizacao.md), [alertas](alertas.md) e [navegação](navegacao.md).
- [Card de qualidade do ar na Home](../app/lib/features/qualidade_ar/presentation/widgets/card_qualidade_ar.dart), [aba de qualidade do ar](../app/lib/features/qualidade_ar/presentation/pages/qualidade_ar_page.dart) e [tela de confirmação da posição no relato](../app/lib/features/denuncia/presentation/pages/relatar_page.dart).
