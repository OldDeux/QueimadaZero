# Arquitetura do aplicativo

O QueimadaZero usa Flutter e Dart, com Clean Architecture organizada por feature. A referência desta revisão é o código de `e68f075`, incluído no resultado do merge local. Os [diagramas de classes](diagrama-de-classes.md) detalham o modelo de domínio, e o [fluxo de navegação](navegacao.md) mostra as rotas da apresentação.

## Estrutura de pastas

```text
app/lib/
├── main.dart          # Firebase, configuração do Firestore, cache de tiles e ProviderScope
├── app.dart           # MaterialApp.router e ouvintes de alertas e da fila
├── core/
│   ├── error/         # exceções técnicas e falhas de domínio
│   ├── geo/           # distâncias e cálculos geográficos
│   ├── presentation/  # menu, ações de topo e estados da interface
│   ├── router/        # GoRouter e caminhos
│   ├── theme/
│   ├── usecase/
│   └── result.dart    # Success ou Failed
└── features/
    ├── alertas/
    ├── configuracoes/
    ├── denuncia/
    ├── dicas/
    ├── focos/
    ├── localizacao/
    ├── qualidade_ar/
    └── usuario/
```

| Feature | Domínio e contratos | Dados e apresentação |
| --- | --- | --- |
| [Alertas](../app/lib/features/alertas) | `AlertaProximidade`, `PreferenciasAlerta`, `VerificarProximidade`, `MarcarAlertaVisto` e `AlertasRepository`. | `AlertasRepositoryImpl` usa fonte local. O monitor observa posição e focos; o ouvinte abre a tela de alerta e aciona som e vibração. O histórico consulta os avisos locais. |
| [Configurações](../app/lib/features/configuracoes) | A feature tem apenas apresentação própria. | `ConfiguracoesPage` usa os providers de usuário, localização e alertas para saída, controle de GPS, som e vibração. |
| [Denúncia](../app/lib/features/denuncia) | `Foto`, `IdentificadorRelato`, `RelatoPendente`, `RelatoFumaca`, `EnfileirarRelato`, `EnviarFila` e `AgruparRelatos`. | Câmera via `image_picker`, processamento com `image`, fila e registro de envios com `SharedPreferences`, envio pelo `EnvioRelatosFirebaseRepository`. O repositório de leitura de relatos ainda tem apenas a implementação demonstrativa. |
| [Dicas](../app/lib/features/dicas) | `Dica`, `ListarDicas` e `DicasRepository`. | `DicasRepositoryImpl` lê `DicasLocalDataSource`. A página exibe orientações locais. |
| [Focos](../app/lib/features/focos) | `Foco`, `FocosAtivos`, `Vento`, `ListarFocosAtivos`, `ClassificarPrioridade` e `EstimarFumaca`. | `FocosRepositoryImpl` combina fontes INPE, Open-Meteo e cache local. Home alterna mapa e lista. O provider de prioridade usa AQI, distância e os demais fatores disponíveis. |
| [Localização](../app/lib/features/localizacao) | `Posicao`, `PermissaoLocalizacao`, `AcompanharPosicao` e `LocalizacaoRepository`, além das ações de rastreamento. | `LocalizacaoRepositoryImpl` combina `GeolocatorDataSource` com preferências locais. A tela explica o uso do GPS antes de pedir permissão ao sistema. |
| [Qualidade do ar](../app/lib/features/qualidade_ar) | `QualidadeAr`, `NivelQualidadeAr`, `BuscarQualidadeAr` e `QualidadeArRepository`. | `QualidadeArRepositoryImpl` usa Open-Meteo e a última medição local próxima como reserva. Card e aba observam o mesmo provider, com atualização a cada cinco minutos. |
| [Usuário](../app/lib/features/usuario) | `Usuario`, `UsuarioRepository` e os casos de uso `Entrar`, `BuscarUsuario` e `Sair`. | `UsuarioRepositoryImpl` grava o nome em preferências. O roteador usa o estado do perfil local. A sessão do Firebase é separada. |

## Direção das dependências

| Camada | Responsabilidade |
| --- | --- |
| Domínio | Entidades, regras e contratos. Usa abstrações compartilhadas de `core/` e tipos de domínio necessários de outras features, como `Posicao` em qualidade do ar. Fica independente dos SDKs de Flutter e Firebase. |
| Dados | Implementa contratos, converte dados externos e usa SDKs, HTTP ou armazenamento local. Conhece os tipos do domínio e as falhas compartilhadas. |
| Apresentação | Páginas, widgets e providers. Consome casos de uso e estados. Os providers montam as implementações de dados e podem combinar estados entre features. |

```mermaid
flowchart LR
    Tela["Página ou widget"] --> Provider["Provider Riverpod"]
    Provider --> Caso["Caso de uso do domínio"]
    Caso --> Contrato["Contrato do repositório no domínio"]
    Provider -->|Monta e injeta| Dados["Implementação do repositório"]
    Dados -->|Implementa| Contrato
    Dados --> Fonte["Fonte de dados, API, SDK ou cache"]
```

Em dicas, `DicasPage` observa `dicasProvider`, que chama `ListarDicas`. O caso de uso conhece o contrato `DicasRepository`. A implementação `DicasRepositoryImpl` consulta a fonte local. A mesma separação permite testar o caso de uso, a implementação ou a tela em isolamento. [Providers de dicas](../app/lib/features/dicas/presentation/providers/dicas_providers.dart)

## Integrações e persistência

- **INPE e Open-Meteo.** As fontes remotas consultam diretamente focos, vento e AQI. O último resultado ambiental compatível com a região pode servir de reserva em caso de falha. A estimativa de fumaça usa vento e focos salvos, e a prioridade considera apenas fatores disponíveis. O cache ambiental hoje é de reserva. A estratégia completa de leitura local seguida de atualização remota permanece na #18. [Focos](focos.md) · [Fumaça](fumaca-vento.md) · [Prioridade](prioridade-focos.md)
- **Mapa.** O cache de tiles reutiliza trechos já visualizados. Focos salvos são dados distintos do mapa base. O servidor público do OpenStreetMap não permite pré-carregar regiões inteiras. [Mapa offline](mapa-offline.md)
- **Relatos.** `EnfileirarRelato` persiste primeiro no dispositivo; `EnviarFila` processa itens, registra confirmações e mantém falhas para retentativa. `DenunciaModel` converte os dados de domínio para `GeoPoint`, `Timestamp` e `Blob`. `FirestoreDenunciaDataSource` abre sessão anônima quando necessário e grava dois documentos no mesmo lote. A persistência nativa do Firestore fica desativada para que a fila local controle o reenvio. A verificação de reenvio consulta a ocorrência pelo ID. A consulta por área ainda não alimenta o agrupamento. [Fila](fila-relatos.md) · [Envio anônimo](envio-anonimo.md) · [Modelagem](modelagem-firestore.md)
- **Alertas.** O monitor executado no app usa a posição e os focos para gerar alertas locais, e o histórico fica no dispositivo. O SDK Android do FCM está incluído. A publicação, os tópicos regionais, os tokens e a recepção em segundo plano dependem da #22. O projeto não usa Cloud Functions no fluxo atual. [Alertas](alertas.md) · [#22](https://github.com/OldDeux/QueimadaZero/issues/22)

## Estado e tratamento de falhas

Providers simples montam os contratos e os casos de uso. `FutureProvider` carrega informações como AQI, `StreamProvider` acompanha dados como conectividade e GPS, e notifiers gerenciam ações como controle de rastreamento e envio da fila. Os widgets observam os estados com Riverpod. A atualização periódica do AQI, as tentativas da fila e os botões de nova tentativa têm gatilhos próprios. O retry automático geral é desativado no `ProviderScope`.

Fontes externas sinalizam exceções técnicas, e os repositórios retornam `Success` ou `Failed` com tipos de falha do app. Um repositório pode devolver dados salvos ao falhar na rede. Onde o provider converte uma falha em `AsyncError`, a interface pode usar `AsyncValueView` para mostrar progresso, erro, tentativa ou conteúdo. Fluxos como o formulário de denúncia também mostram erros próprios. [Resultado](../app/lib/core/result.dart) · [Estados assíncronos](../app/lib/core/presentation/async_value_view.dart)

## Testes e desenvolvimento

O projeto usa testes Flutter de domínio, fontes de dados e widgets, com fontes falsas e `overrideWithValue` nos pontos de composição. Por exemplo, os testes da página de dicas substituem o repositório. O Firebase Emulator Suite verifica permissões, consistência do lote e limites dos campos. A suíte Flutter do envio cobre o mapeamento e o adaptador. Docker fornece o ambiente local, e o GitHub Actions verifica formato, análise e testes Flutter. A validação final em aparelho básico é uma atividade separada. [Testes automatizados](testes-automatizados.md) · [Testes de dicas](../app/test/features/dicas/presentation/dicas_page_test.dart) · [Testes de envio](../app/test/features/denuncia/data/envio_firebase_test.dart) · [CI](../.github/workflows/ci.yml)
