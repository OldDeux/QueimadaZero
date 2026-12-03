# Agrupamento de relatos

Várias pessoas podem relatar a mesma fumaça. O app junta os relatos da mesma ocorrência e liga cada grupo ao foco do INPE mais perto (#24). O código fica em `app/lib/features/denuncia/domain/usecases/agrupar_relatos.dart`.

## Para que serve

* **Um marcador por foco.** Os relatos ligados a um foco não ganham marcador próprio no mapa: aparecem no foco como "3 relatos de fumaça".
* **Um alerta por foco.** O alerta de proximidade ([`alertas.md`](alertas.md)) continua sendo gerado pelo foco, e cada foco gera no máximo um alerta. Relatos novos do mesmo fogo não geram alertas novos.
* **Prioridade.** A quantidade de relatos do foco entra na prioridade ([`prioridade-focos.md`](prioridade-focos.md)).
* **Fumaça que o satélite ainda não viu.** Um grupo sem foco do INPE por perto aparece no mapa como uma nuvem e na lista, na seção "Fumaça relatada sem foco do satélite".

## Regra

1. Ficam só os relatos das últimas 24 horas, a mesma janela dos focos ([`focos.md`](focos.md)).
2. Os relatos são lidos do mais antigo para o mais novo. Cada relato entra no primeiro grupo que cumpre as duas condições:
   * o centro do grupo, que é a média das posições dos relatos, está a até **3 km**;
   * o último relato do grupo chegou há até **6 horas**.
3. Se nenhum grupo serve, o relato abre um grupo novo.
4. Cada grupo é ligado ao foco do INPE mais perto do centro, a até **5 km**. Sem foco nessa distância, o grupo fica sem foco.
5. Se dois grupos forem ligados ao mesmo foco, por exemplo de manhã e à tarde, os relatos dos dois são somados no foco.

### Por que esses números

* **3 km:** a posição do relato é a de quem viu a fumaça, e não a do fogo. Quem vê a mesma fumaça costuma estar no mesmo bairro.
* **6 horas:** uma queimada costuma durar horas. Um relato no mesmo lugar depois disso é tratado como outra ocorrência.
* **5 km até o foco:** é maior que o raio do grupo porque a pessoa vê a fumaça de longe.

A comparação é feita com o centro do grupo, e não com qualquer relato dele. Assim, uma cadeia de relatos a 3 km um do outro não vira um grupo que atravessa a cidade inteira.

## De onde vêm os relatos

Os relatos são as `ocorrencias` do Firestore, de todas as pessoas (#26, [`envio-anonimo.md`](envio-anonimo.md)):

* o `RelatosFirebaseRepository` lê as ocorrências das últimas 24 horas (no máximo 500, das mais novas para as mais antigas) e deixa só as que estão dentro da área de busca. O Firestore não busca por raio, então esse filtro é feito no celular, sem índice composto nem mudança nas regras;
* a leitura acontece junto com a atualização dos focos, a cada 10 minutos;
* se a leitura falhar, os focos do INPE continuam aparecendo, só sem a contagem de relatos;
* com `--dart-define=FOCOS_DEMONSTRACAO=true`, o `RelatosDemonstracaoRepository` traz 3 relatos perto do foco do Parque da Cidade e 2 relatos longe de qualquer foco.

## Para as outras issues

* **Leitura para o mapa:** a posição e o horário já estão em `ocorrencias`. Falta fornecer ao `relatosRepositoryProvider` uma implementação de leitura por área que preserve o contrato `RelatosRepository`. [Modelo e envio](modelagem-firestore.md)
* **#14 (Meus relatos):** o protótipo prevê o status "Confirmado". Uma possibilidade é derivá-lo da associação a um foco do INPE ou a um grupo de relatos. O fluxo atual mostra somente as pendências locais.
* **#22 (notificações por região):** a fumaça relatada sem foco ainda não gera alerta. Avisar por ela é uma decisão para quando as notificações existirem.

## Testes

Em `app/test/features/denuncia/domain/agrupar_relatos_test.dart`:

* relatos perto e na mesma hora viram um grupo só;
* relatos a mais de 3 km ou com mais de 6 horas entre si ficam em grupos diferentes;
* o grupo é ligado ao foco a até 5 km, e sem foco perto fica como fumaça relatada;
* dois grupos do mesmo foco somam os relatos;
* relatos de mais de 24 horas ficam de fora, e a falha da fonte é repassada.

A lista com os relatos fica testada em `app/test/features/focos/presentation/focos_proximos_test.dart`.
