# QueimadaZero

[![CI](https://github.com/OldDeux/QueimadaZero/actions/workflows/ci.yml/badge.svg)](https://github.com/OldDeux/QueimadaZero/actions/workflows/ci.yml)

Projeto de aplicação voltado para alertas de queimadas, monitoramento de focos e apoio à prevenção dos impactos causados pela fumaça.

O aplicativo tem como proposta reunir informações sobre queimadas, permitir notificações de fumaça e ajudar diferentes usuários, como moradores, brigadistas, bombeiros e agentes ambientais, a acompanhar situações de risco.

## Estado da entrega

A Home reúne AQI e focos do INPE, com mapa de calor, lista e cache de trechos vistos. O app oferece geolocalização sob controle do usuário, alertas locais, orientações respiratórias e registro de fumaça com foto e GPS confirmado. A fila local envia denúncias por Auth anônimo e Firestore. [Navegação](docs/navegacao.md) · [Escopo](docs/escopo.md) · [Arquitetura](docs/arquitetura.md)

Ainda faltam a consulta de ocorrências por área para o mapa e o agrupamento, o push regional em segundo plano e a validação da versão final em smartphone básico. O mapa offline reutiliza trechos já vistos. [Requisitos](docs/requisitos.md) · [#70](https://github.com/OldDeux/QueimadaZero/issues/70)

## Integrantes

* **Laura de Jesus Lima Brito**
* **Marcos Araújo Goulart**
* **Victor Felipe Santos Melo**
* **Vitória Maíra Evangelista Ribeiro**
* **Thaíssa da Silva Araujo**

## Turma

**PROGRAMAÇÃO PARA DISPOSITIVOS MÓVEIS - GP0161NOT05A**

## Responsabilidades

> As atualizações do `README.md` e do `CHANGELOG.md` são de responsabilidade conjunta do grupo: cada integrante atualiza sua própria seção de responsabilidades a cada nova atividade, e o fechamento final do `CHANGELOG.md` fica a cargo de quem estiver responsável pela documentação da atividade.

### Laura de Jesus Lima Brito

Responsável pelos tópicos:

* Objetivo e proposta de valor;
* Personalidade, identidade e experiência;
* Criação das personas;
* Definição dos requisitos não funcionais;
* Elaboração das `justificativas.md`.

### Marcos Araújo Goulart

Responsável pelos tópicos:

* Funcionalidades e características já definidas;
* Restrições e condições;
* Pontos de atenção;
* Criação da pesquisa;
* Definição do CRUD e da relação com as personas;
* Elaboração das `justificativas.md`.

### Victor Felipe Santos Melo

Responsável por:

* Liderança do grupo;
* Criação e organização inicial do repositório;
* Criação de benchmark;
* Criação do `docs/requisitos.md` e definição das funcionalidades e priorização;
* Criação e organização do protótipo de alta fidelidade.

### Vitória Maíra Evangelista Ribeiro

Responsável por:

* Criação do `README.md`;
* Problema;
* Público e usuários;
* Contexto de uso;
* Criação de benchmark;
* Definição dos requisitos funcionais;
* Organização dos fluxos e da navegação dos protótipos.

### Thaíssa da Silva Araujo

Responsável por:

* Elaboração do slide;
* Definição da funcionalidade mais importante, relação com o problema/pesquisa e considerações finais;
* Criação e organização do protótipo de baixa fidelidade.

## Contribuições da Unidade II

A evolução do aplicativo é acompanhada nas [issues](https://github.com/OldDeux/QueimadaZero/issues), nos pull requests e no [Project da Unidade II](https://github.com/users/marcos-grocha/projects/4).

- `OldDeux`: elaboração dos diagramas UML e da documentação dos modelos de domínio da Unidade II.
- `lauralimab`: tela de dicas respiratórias (#13, PR #43 incorporado à `main`).
- `lauralimab`: interfaces de Alertas e Meus relatos (#14, PR #44 incorporado) e integração da tela de alertas ao histórico local na `main` (PR #73).
- `lauralimab`: atualização da documentação da Unidade II (#31, PR #45 incorporado).
- `OldDeux`: elaboração da modelagem do Firestore e do mapeamento das entidades Dart para a Unidade II.

Esses registros complementam as responsabilidades anteriores. O [planejamento em sprints](docs/sprints.md#6-contribuições-individuais-verificadas) reúne evidências de autoria, atribuição e revisão. Cada integrante deve conferir sua seção e atualizar as entregas que ainda não estejam registradas.

## Organização do projeto

A documentação das atividades está sendo organizada dentro do repositório para manter as contribuições do grupo registradas e facilitar o acompanhamento das alterações realizadas durante o desenvolvimento.

Os principais arquivos de documentação são:

* `README.md` — informações gerais do projeto e integrantes;
* `docs/estudo-de-caso.md` — análise do estudo de caso;
* `docs/pesquisa.md` — pesquisa sobre o problema e necessidades dos usuários;
* `docs/benchmark.md` — análise de soluções semelhantes ao QueimadaZero;
* `docs/personas.md` — personas do projeto;
* `docs/requisitos.md` — funcionalidades, requisitos funcionais, requisitos não funcionais, CRUD e priorização;
* [`docs/escopo.md`](docs/escopo.md) — objetivos, limites, estado das entregas e critérios de aceitação da Unidade II;
* [`docs/eap.md`](docs/eap.md) — estrutura hierárquica e dicionário dos pacotes de trabalho das Unidades I e II;
* [`docs/sprints.md`](docs/sprints.md) — planejamento, incrementos reconstruídos pelo histórico e dependências para a entrega;
* `docs/apresentacaoRequisitos.pdf` — apresentação dos principais requisitos e funcionalidades;
* `docs/prototipoBaixaFidelidade.pdf` — protótipo de baixa fidelidade;
* `docs/prototipoAltaFidelidade.pdf` — protótipo de alta fidelidade;
* `docs/justificativas.md` — justificativas das decisões de UI/UX;
* `docs/arquitetura.md` — Clean Architecture do app e como criar uma funcionalidade;
* [`docs/diagrama-de-classes.md`](docs/diagrama-de-classes.md) — modelos de domínio e seus relacionamentos em UML;
* [`docs/diagrama-de-casos-de-uso.md`](docs/diagrama-de-casos-de-uso.md) — atores, ações disponíveis e fluxos previstos na Unidade II;
* [`docs/navegacao.md`](docs/navegacao.md) — telas, rotas, fluxos reais e roteiro de demonstração;
* `docs/localizacao.md` — como o app usa o GPS e respeita a escolha de desligar a localização;
* `docs/alertas.md` — alerta de proximidade: raio, regra contra repetição, som e vibração;
* `docs/focos.md` — focos do INPE: de onde vêm, regras, falhas e cache;
* `docs/fila-relatos.md` — fila de relatos sem internet: envio, reenvio e limites;
* [`docs/envio-anonimo.md`](docs/envio-anonimo.md) — sessão anônima, lote do Firestore e tratamento de reenvio;
* `docs/agrupamento-relatos.md` — agrupamento dos relatos de fumaça: regra, distâncias e fonte dos relatos;
* `docs/prioridade-focos.md` — prioridade dos focos: fórmula, pesos e fatores;
* `docs/fumaca-vento.md` — fumaça estimada pelo vento quando o INPE não atualiza;
* `docs/foto-relato.md` — foto do relato (compressão e remoção do EXIF) e envio sem duplicar;
* [`docs/modelagem-firestore.md`](docs/modelagem-firestore.md) — coleções, regras de acesso e mapeamento das entidades Dart;
* `docs/mapa-offline.md` — mapa sem internet: o que fica salvo e por que não há download de região;
* `docs/testes-automatizados.md` — os testes de cada cenário da #30 e como eles evitam a rede;
* `docs/relatorio-ia-marcos.md` e `docs/relatorio-ia-laura.md` — relatórios de uso de inteligência artificial na Unidade II;
* `CHANGELOG.md` — registro das alterações feitas no projeto.

O código do aplicativo fica em `app/`, e o ambiente para rodá-lo está em `Dockerfile` e `docker-compose.yml` (veja [Ambiente de desenvolvimento](#ambiente-de-desenvolvimento)).

## Ambiente de desenvolvimento

O app fica na pasta `app/` e é desenvolvido em Flutter **3.47.9** (Dart 3.13.7). Para todo o grupo usar a mesma versão sem instalar o SDK, o Flutter roda dentro do Docker.

### Pré-requisitos

* [Docker Desktop](https://www.docker.com/products/docker-desktop/) no Windows e no macOS, ou Docker Engine com o plugin Compose no Linux.

### Primeira vez

Na raiz do repositório, gere a imagem (só precisa fazer de novo quando o `Dockerfile` mudar):

```bash
docker compose build
```

### Comandos do dia a dia

Tudo o que vem depois de `flutter` no comando normal vai depois de `docker compose run --rm flutter`:

```bash
docker compose run --rm flutter pub get
docker compose run --rm flutter analyze
docker compose run --rm flutter test
```

Para adicionar um pacote: `docker compose run --rm flutter pub add <pacote>`.

Antes de abrir um PR, formate o código, senão o CI falha:

```bash
docker compose run --rm --entrypoint dart flutter format lib test
```

### CI

Todo PR para a `main` roda o workflow [CI](.github/workflows/ci.yml) no GitHub Actions, que verifica a formatação, roda o `flutter analyze` e o `flutter test`. A versão do Flutter é lida do `Dockerfile`, então o CI usa sempre a mesma do ambiente local. Se o CI falhar, o resultado aparece no próprio PR.

### Observações

* A pasta `app/` é compartilhada com o container: o código é editado normalmente na sua máquina, no editor de sua preferência.
* Os pacotes baixados ficam no volume `pub-cache`, então o `pub get` só baixa o que mudou.
* No Git Bash do Windows, se algum caminho for convertido de forma errada, rode antes `export MSYS_NO_PATHCONV=1`.
* O Docker prepara as versões Web e Android para testes; ele não inicia um emulador nem abre o aplicativo diretamente no celular.

### Visualizar o aplicativo no navegador

Com o Docker Desktop em execução, na raiz do repositório:

```bash
docker compose run --rm -p 8080:8080 flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080
```

Abra `http://127.0.0.1:8080` no navegador do mesmo computador e mantenha o terminal em execução. Esse comando serve o app em modo de desenvolvimento; não gera um pacote de produção.

### Compilar a versão Web

Na raiz do repositório, com o Docker em execução:

```bash
docker compose run --rm flutter build web
```

Os arquivos compilados são gerados em `app/build/web/`.

### Gerar e instalar o APK de teste (Android)

A pasta `app/android/` faz parte do projeto. Para gerar um APK de debug com o Android SDK dentro do Docker:

```bash
docker compose build flutter-android
docker compose run --rm flutter-android build apk --debug
```

O APK é gerado em `app/build/app/outputs/flutter-apk/app-debug.apk` na máquina local (a pasta `app/` está compartilhada com o container). Para instalar em um celular Android, transfira o arquivo via USB ou outro meio de sua confiança, abra-o no aparelho e autorize a instalação pela origem utilizada caso o sistema solicite. Desative a autorização após o teste.

Essa é uma compilação **de debug**, destinada a testes e demonstrações, não à publicação na Play Store. A instalação e a navegação entre as telas foram verificadas em um aparelho Android em 26/11/2026 (issue #35). A validação da versão final em aparelho básico é acompanhada na #70.

### Firebase

O Firebase Core é inicializado no Android e na Web. O Android usa `app/android/app/google-services.json`, e o Flutter usa `app/lib/firebase_options.dart`. Use as configurações de cliente do projeto da equipe e mantenha as credenciais administrativas fora do repositório.

O build Android inclui o SDK nativo do Firebase Cloud Messaging (FCM) pelo Gradle.

O projeto usa o plano Spark. As regras do Firestore permitem criar denúncias com uma sessão anônima e validam o formato do hash. Quando há foto, as regras também verificam se o hash é o SHA-256 dos bytes enviados. O documento guarda a denúncia sem UID. O formulário exige foto tratada, e as regras aceitam a ausência do campo; quando enviado, ele contém bytes de até 500 KiB e fica fora dos índices.

O envio da #26 cria `denuncias/{hash}` e `ocorrencias/{hash}` no mesmo lote, usando o hash como ID dos dois documentos. A coleção `ocorrencias` contém só `hash`, `localizacao` e `registradaEm` e permite leitura a sessões autenticadas, inclusive anônimas. A coleção `denuncias` permite apenas criação pelo app e guarda também `recebidaEm` com o timestamp do servidor. A descrição, quando informada, pode ter até 200 caracteres. O horário do relato pode ser anterior ao recebimento, como nos envios da fila offline. [Envio anônimo](docs/envio-anonimo.md) · [PR #75](https://github.com/OldDeux/QueimadaZero/pull/75)

Para testar as regras, use o Firebase CLI, o Java e o Node.js na máquina local. Na raiz do repositório:

```bash
firebase emulators:exec --only auth,firestore --project demo-queimadazero "node --test scripts/test-firestore-rules.mjs"
```

O comando inicia os emuladores, roda os testes com dados fictícios e encerra os serviços. A suíte usa o projeto de demonstração e a porta 8080 para o Firestore. Pare o servidor Web local se ele estiver usando essa porta.

## Repositório

[OldDeux/QueimadaZero](https://github.com/OldDeux/QueimadaZero)
