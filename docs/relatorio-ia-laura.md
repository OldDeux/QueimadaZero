# Relatório de utilização de Inteligência Artificial — QueimadaZero

**Ferramenta utilizada:** ChatGPT (OpenAI)  
**Modelo:** GPT-6.2  
**Etapa:** Unidade II  
**Atualizado em:** 04/12/2026

## Utilização da IA

O ChatGPT foi utilizado como ferramenta de apoio técnico no desenvolvimento das minhas tarefas no projeto QueimadaZero, auxiliando na análise da estrutura do código, implementação de funcionalidades, criação de testes automatizados, interpretação de erros e resolução de conflitos no GitHub. As sugestões foram integradas à estrutura existente em Flutter e Dart, seguindo a Clean Architecture e o Riverpod.

As principais tarefas desenvolvidas com auxílio da IA foram:

- **Task #12 — Relato de fumaça:** interface, integração da câmera e galeria, processamento de imagens, confirmação do GPS e integração com a fila offline (PRs #46, #56 e #71).
- **Task #13 — Dicas respiratórias:** organização da interface de orientações, destaque para grupos de risco e disponibilidade offline (PR #43).
- **Task #14 — Alertas e Meus relatos:** interfaces, histórico de alertas de proximidade e histórico local dos relatos enviados e pendentes (PRs #44, #73 e #76).
- **Task #18 — Cache ambiental:** estratégia offline-first para focos de queimadas e qualidade do ar, com apresentação dos dados salvos antes da resposta da API e preservação do horário e da região da consulta (PR #91).
- **Task #31 — Documentação:** atualização dos requisitos, personas, justificativas e registros de desenvolvimento da Unidade II (PR #45).
- **Task #35 — Build Android e Web:** configuração do ambiente Docker para compilação e execução do aplicativo (PR #47).
- **Task #70 — Validação Android:** geração do APK de release ARM64, medição do tamanho, identificação da compatibilidade mínima e documentação da validação física (PR #92).
- **Tasks #83 e #84 — Detalhes e exclusão de relatos:** tela de detalhes integrada aos filtros e status da #82, confirmação de exclusão e remoção local do histórico e da fila, preservando a proteção contra duplicidades e as regras do Firebase (PR #90).
- **Tasks #85 e #86 — Mapa offline e mapa de calor:** consulta do status real do cache nas configurações, alternância entre marcadores e calor, legenda de intensidade e filtro das últimas 24 horas (PR #88).

## Resolução de erros e conflitos

A IA auxiliou na interpretação de logs e na identificação de soluções pontuais, sem descartar as contribuições dos demais integrantes. Entre os principais exemplos estão:

- Integração do histórico de relatos com o envio anônimo ao Firebase, desenvolvido por outra integrante, preservando as duas implementações e corrigindo dois testes após o merge (PR #76).
- Resolução da divergência entre branches na integração dos detalhes e da exclusão de relatos, correção de um problema de responsividade em telas de 320 px e da formatação exigida pelo CI (PR #90).
- Correção da tipagem das interfaces de cache em Dart e adequação do teste de integração do AQI à atualização assíncrona com `StreamProvider`, mantendo as verificações de prioridade dos focos (PR #91).
- Diagnóstico de falha de comunicação com o Docker Engine e orientação para reiniciar o ambiente WSL e compilar somente para ARM64, permitindo gerar o APK de release (Task #70).

Também auxiliou na organização de branches, elaboração de commits e Pull Requests, revisão de alterações e acompanhamento do GitHub Actions.

## Resultados

- 13 Pull Requests de minha autoria incorporados à `main` na Unidade II (#43, #44, #45, #46, #47, #56, #71, #73, #76, #88, #90, #91 e #92).
- Ampliação da suíte de testes do projeto de 249, no PR #76, para 288 testes aprovados após o PR #92, sem problemas no Flutter Analyze ([GitHub Actions](https://github.com/OldDeux/QueimadaZero/actions/runs/47386921005)).
- APK ARM64 de release com 23,8 MB e compatibilidade mínima com Android 7.0 (API 24), com funcionamento geral validado em um Samsung Galaxy A55 5G ([validação Android](validacao-android.md)).

## Considerações finais

A utilização da inteligência artificial contribuiu para a produtividade, aprendizagem e qualidade das minhas implementações. As sugestões foram revisadas e submetidas à execução e aos testes aplicáveis, mantendo a responsabilidade humana pelas decisões técnicas e pela integração ao projeto.

A validação em smartphone de baixo desempenho permanece pendente na #70. A exclusão de relatos da #84 é exclusivamente local; eventual exclusão no Firestore depende de decisão da equipe. Os testes automatizados não substituem a validação completa em ambiente real.
