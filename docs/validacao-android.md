# Validação Android — Task #70

**Data:** 04/12/2026  
**Referência:** [Issue #70](https://github.com/OldDeux/QueimadaZero/issues/70)

## Ambiente de compilação

* Flutter 3.47.9 e Dart 3.13.7.
* Docker Desktop com WSL 2.
* Build em modo release para ARM64.

Na raiz do repositório:

```bash
docker compose build flutter-android
docker compose run --rm flutter-android build apk --release --target-platform android-arm64 --split-per-abi
```

## Resultados da compilação

| Item | Resultado |
| --- | --- |
| APK | `app-arm64-v8a-release.apk` |
| Caminho | `app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` |
| Tamanho informado pelo build | 23,8 MB |
| Tempo da tarefa Gradle | 612,8 segundos (aproximadamente 10 min 13 s) |
| Versão do aplicativo | 1.0.0 |
| Código da versão | 2001 |
| Identificador | `com.example.queimada_zero` |
| Arquitetura | `arm64-v8a` |
| Android mínimo | Android 7.0 (API 24) |
| Android alvo | Android 16 (API 36) |
| SDK de compilação | API 36 |

Os metadados foram extraídos do APK com o `aapt dump badging`.

## Dispositivo utilizado

* Samsung Galaxy A55 5G.
* Memória RAM: 8 GB.
* Armazenamento: 256 GB.
* Sistema operacional informado: Android 17.
* Interface informada: One UI 9.0.

## Validação

* Compilação de release concluída com sucesso.
* Funcionamento geral em dispositivo físico aprovado conforme relato da integrante responsável pela validação.
* CI da `main` após o PR #91: 288 testes aprovados, sem problemas na análise estática ([GitHub Actions](https://github.com/OldDeux/QueimadaZero/actions/runs/47322746274)).

O APK específico para ARM64 evita incluir bibliotecas nativas das outras arquiteturas. A compilação usa identificador provisório e assinatura de debug, sendo destinada a testes acadêmicos, não à distribuição definitiva pela Play Store.

## Pendências e limitações

O Galaxy A55 5G é um aparelho intermediário, não um smartphone básico com pouca memória. A validação de desempenho em dispositivo de entrada ou emulador com memória limitada ainda precisa ser realizada. Também falta registrar individualmente os resultados da abertura do aplicativo, do mapa e do envio de relato. Não foram medidas RAM em execução, tempo de abertura ou fluidez por métricas objetivas.

A issue #70 permanece aberta até a comprovação dos critérios restantes.
