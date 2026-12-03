# Testes automatizados

Os testes Flutter rodam no [CI](../.github/workflows/ci.yml) nos PRs para a `main` e podem rodar no Docker:

```powershell
docker compose run --rm flutter test
```

## Os 5 cenários da #30

| Cenário | Arquivo (em `app/test/features/`) | Principais testes |
| --- | --- | --- |
| Distância entre a pessoa e o foco | `alertas/domain/verificar_proximidade_test.dart` | "é zero no mesmo ponto", "1 grau de latitude vale cerca de 111 km", "ao chegar perto de um foco, gera o alerta dele" |
| Prioridade dos focos | `focos/domain/classificar_prioridade_test.dart` | "foco a 1 km é prioridade alta só pela distância", "foco em área urbana a 5 km é alta, na mata é média", "fator sem fonte sai da conta em vez de contar como zero" |
| Agrupamento de ocorrências | `denuncia/domain/agrupar_relatos_test.dart` | "relatos perto e na mesma hora viram um grupo só", "o mesmo lugar 7 horas depois é outra ocorrência", "o grupo é ligado ao foco do INPE a até 5 km" |
| Erro 500 e timeout da API | `focos/data/focos_inpe_datasource_test.dart`, `focos/data/focos_repository_impl_test.dart` e `focos/presentation/focos_proximos_test.dart` | "erro 500 vira ServerException", "INPE que demora demais vira NetworkException", "erro do INPE vira ServerFailure", "sem rede e sem cache, mostra o erro e tenta de novo" |
| Fila offline enviando ao reconectar | `denuncia/domain/fila_relatos_test.dart` | "sem rede, para e guarda mais uma tentativa", "ao reconectar, envia o que ficou na fila", "relato já enviado só sai da fila, sem duplicar" |

## Firebase

O [teste Flutter do envio](../app/test/features/denuncia/data/envio_firebase_test.dart) verifica o formato do lote, a integração do repositório com a fila e as respostas a falhas com dependências falsas. A [suíte de regras](../scripts/test-firestore-rules.mjs) roda em emuladores locais, com as instruções do [README](../README.md#firebase). Nenhuma das duas substitui a verificação da versão final em aparelho básico.

## Como os testes evitam a rede

* **INPE:** `MockClient` do pacote `http` responde no lugar do servidor.
* **Mapa:** `TileProviderFalso` (`focos/mapa_falso.dart`) troca os tiles da internet.
* **Fila e envio:** os fakes de `denuncia/fakes.dart` guardam a fila e os envios em memória.
* **Timeout:** o `FocosInpeDataSource` aceita um `limite` menor, para o teste não esperar os 15 segundos.
