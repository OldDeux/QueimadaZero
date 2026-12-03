# Fila de relatos sem internet

Quem vê fumaça pode estar sem sinal. Por isso, o relato é guardado no celular e enviado quando a conexão voltar (#29). O código fica em `app/lib/features/denuncia/domain/usecases/fila_relatos.dart`.

## Como funciona

1. **Ao tocar em "Enviar relato"**, o `EnfileirarRelato` guarda na fila a foto já tratada ([`foto-relato.md`](foto-relato.md)), a posição confirmada na tela, a descrição e a hora.
   * Todo relato passa pela fila, com ou sem internet. Assim existe um só caminho de envio, e nenhum relato se perde se o app fechar no meio.
   * A mesma foto não entra duas vezes na fila. Se ela já foi enviada antes (#28), o app avisa e não guarda de novo.
2. **O `EnviadorFila` tenta enviar:**
   * logo depois do toque em "Enviar";
   * quando o celular volta a ter rede;
   * a cada 2 minutos, porque estar numa rede não garante internet;
   * quando a pessoa toca em "Tentar enviar agora", em "Meus relatos".
3. **O `EnviarFila` envia do mais antigo para o mais novo:**
   * se o envio der certo, registra como enviado (#28) e tira da fila;
   * se falhar, o relato fica com mais uma tentativa. Sem rede, para na hora, porque os próximos também falhariam. Um erro do servidor num relato não segura os outros;
   * um relato que já consta como enviado só sai da fila, sem ir de novo ao servidor.

O id do documento no Firestore é o hash da foto. Mesmo que o app feche entre o envio e o registro, o reenvio não cria um relato repetido.

## Onde aparece

* **Tela "Estou vendo fumaça":** a localização atual com coordenadas e precisão, a descrição e o botão "Enviar relato". O botão só fica ativo com foto e localização confirmada. A posição confirmada fica fixa mesmo se o GPS atualizar; se a localização for desligada, falhar ou a pessoa pedir uma atualização, é preciso confirmar novamente. Depois do toque, o app vai para "Meus relatos" com o aviso "Relato salvo. Ele será enviado assim que houver internet.".
* **Meus relatos:** a seção "Esperando envio" lista os relatos da fila com o status "Na fila", a hora, a descrição e as tentativas que falharam.

## Limites

* **Até 6 relatos na fila.** Cada foto tem até 500 KB, e o armazenamento do navegador guarda só uns 5 MB. Com a fila cheia, o app avisa para a pessoa se conectar antes de relatar de novo, em vez de perder o relato. O banco local da #18 pode aumentar esse limite.
* **Sem servidor ainda.** O envio real é o do Firestore (#26). Até lá, o `envioRelatosRepositoryProvider` devolve `null`: os relatos ficam guardados e "Meus relatos" avisa que o envio ao servidor ainda está em desenvolvimento.
* **Modo de demonstração.** Com `--dart-define=FOCOS_DEMONSTRACAO=true`, o `EnvioDemonstracaoRepository` finge o envio. Dá para ver a fila segurar o relato com a rede desligada e soltar quando ela volta.

## Para as outras issues

* **#26 (envio ao Firebase):** implemente o `EnvioRelatosRepository` com o Firestore, usando o `relato.id.valor` como id do documento, e devolva-o no `envioRelatosRepositoryProvider`. Sem conexão, devolva `NetworkFailure`.
* **#12 (relato):** a tela usa a localização atual (#20) e exige a confirmação do local antes de guardar o relato na fila. A autorização do GPS continua sob controle da pessoa.
* **#14 (Meus relatos):** os relatos enviados ainda não aparecem na lista. O registro de envios (#28) guarda só o id e a hora; mostrar a foto e o status depois do envio pede guardar mais dados.

## Testes

Em `app/test/features/denuncia/domain/fila_relatos_test.dart`:

* o relato vai para a fila com foto, posição, descrição e hora;
* a mesma foto não entra duas vezes, e foto já enviada não volta para a fila;
* com a fila cheia, avisa em vez de perder o relato;
* envia, registra e tira da fila;
* sem rede, para e guarda mais uma tentativa, e ao reconectar envia o que ficou;
* erro do servidor num relato não segura os outros;
* a fila guardada volta igual, com a foto.

As telas ficam testadas em `denuncia/presentation/relatar_page_test.dart` e `alertas/presentation/meus_relatos_page_test.dart`.
