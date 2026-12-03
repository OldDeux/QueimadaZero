# Envio anônimo do relato ao Firebase

O relato de fumaça sai da fila do celular ([`fila-relatos.md`](fila-relatos.md)) e é gravado no Firestore sem nenhum dado de quem relatou (#26). O código fica em `app/lib/features/denuncia/data/`.

## O que é enviado

Cada relato vira dois documentos, gravados juntos no mesmo lote, com o hash como id:

| Documento | Campos | Quem lê |
|---|---|---|
| `denuncias/{hash}` | `hash`, `localizacao`, `registradaEm`, `recebidaEm`, `descricao` (se houver) e `foto` | Ninguém pelo app, só criação |
| `ocorrencias/{hash}` | `hash`, `localizacao`, `registradaEm` | Sessões autenticadas, para o agrupamento (#24) |

* **Foto:** a mesma já tratada na #27, em JPEG, sem EXIF e com até 500 KiB. Vai em bytes no próprio documento, e não no Storage, porque o projeto está no plano Spark (decisão da #8).
* **GPS:** a posição que a pessoa confirmou na tela, como `GeoPoint`.
* **Descrição:** até 200 caracteres. Sem descrição, o campo não vai.
* **Horários:** `registradaEm` é a hora do toque em "Enviar" (pode ser antes do envio, se o relato esperou na fila). `recebidaEm` é preenchido pelo servidor.

## Leitura dos relatos de outras pessoas

As `ocorrencias` também são lidas, para o agrupamento (#24), a contagem de relatos na prioridade dos focos (#23) e a fumaça que só as pessoas viram no mapa (#11).

* A leitura usa a mesma sessão anônima, porque as regras só deixam ler com sessão.
* Traz as ocorrências das últimas 24 horas, no máximo 500, e o filtro da área (30 km) é feito no celular. Assim não precisa de índice composto.
* Só `hash`, `localizacao` e `registradaEm` são lidos. A foto e a descrição ficam em `denuncias`, que ninguém lê pelo app.

## Anonimato

* O app abre uma sessão anônima do Firebase Auth, porque as regras só aceitam gravação com sessão. Essa sessão não tem nome, e-mail nem telefone.
* O UID da sessão **não vai** em nenhum documento. O nome da entrada (#9) também não: ele fica só no celular.
* A foto vai sem os metadados da câmera, então não leva o modelo do celular nem a localização gravada nela.

## Hash de segurança

O hash é o SHA-256 dos bytes da foto (`IdentificadorRelato`, #28). Ele protege contra abuso de três jeitos:

1. **As regras recalculam o SHA-256 da foto** e recusam o documento se ele não bater com o hash. Não dá para mandar uma foto com o hash de outra.
2. **O hash é o id dos dois documentos**, e as regras só deixam criar se eles ainda não existem. O mesmo relato não entra duas vezes, nem com dois toques ao mesmo tempo.
3. **As regras conferem o formato de tudo:** só os campos esperados, hash com 64 caracteres, localização como `GeoPoint`, horário do relato não pode ser no futuro e foto de até 500 KiB.

## Erros

| O que aconteceu | O que o app faz |
|---|---|
| Sem internet, ou o servidor demorou mais de 20 segundos | `NetworkFailure`: o relato continua na fila e sai na próxima tentativa |
| As regras recusaram, mas o relato já está no servidor (o app fechou antes de registrar o envio, por exemplo) | Conta como enviado e tira da fila |
| As regras recusaram por outro motivo | `ServerFailure`: o relato continua na fila com uma tentativa a mais |

O cache offline do Firestore fica desligado (`main.dart`). Os relatos sem internet já esperam na fila do app, então não ficam guardados em dois lugares.

## Testes

`app/test/features/denuncia/data/envio_firebase_test.dart` confere:

* que os documentos têm exatamente os campos das regras, sem UID;
* que o hash é o SHA-256 da foto;
* os tipos de localização e horário, e o corte da descrição;
* os erros do envio;
* a fila enviando pelo Firebase e registrando o envio (#28).

`app/test/features/denuncia/data/leitura_ocorrencias_test.dart` confere a leitura das ocorrências, o filtro da área, os erros e os relatos reais entrando no agrupamento.

As regras em si têm os testes do emulador da #8 (`scripts/test-firestore-rules.mjs`).
