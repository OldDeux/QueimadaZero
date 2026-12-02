# Foto do relato

Este documento trata da foto do relato e de como o mesmo relato não é enviado duas vezes.

A foto do relato "Estou vendo fumaça" passa por um tratamento antes de ser enviada ou guardada na fila. O código fica em `app/lib/features/denuncia/`.

## Por que

* **Privacidade.** O relato é anônimo (#26). Mas a foto de um celular guarda metadados (EXIF): a localização exata, a data e o modelo do aparelho. Esses dados poderiam identificar quem relatou, então todos saem do arquivo. A localização do relato vai separada, só com o que a pessoa confirmou na tela.
* **Internet fraca.** Perto de uma queimada, a conexão costuma ser ruim. A foto de uma câmera de celular tem de 3 a 8 MB, e a foto tratada nunca passa de 500 KiB.

## O que é feito

1. **Rotação.** O celular grava no EXIF se a foto foi tirada em pé. A rotação é aplicada na imagem antes de apagar o EXIF, senão a foto ficaria deitada.
2. **Tamanho.** O lado maior é reduzido para 1600 px. Uma foto menor que isso não é aumentada.
3. **Metadados.** Todo o EXIF sai, inclusive a localização, a data, o modelo do celular e a miniatura.
4. **Compressão.** A foto vira JPEG com qualidade 80. Se passar de 500 KiB, a qualidade cai para 70, 60 e 50, até caber. Se nem a 50 couber, como numa foto cheia de detalhes, o lado da foto encolhe 20% por vez até caber. As regras do Firestore (#8) recusam fotos maiores.

O resultado é sempre um JPEG, mesmo que a foto original seja PNG ou outro formato.

O processamento usa o pacote `image`, em Dart puro, que funciona no Android e na web. Ele roda fora da thread da interface (`compute`), para a tela não travar enquanto a foto é tratada.

Os valores ficam em `processador_imagem_datasource.dart`: `ladoMaximoPx`, `tamanhoAlvoBytes`, `qualidadesJpeg` e `fatorReducao`.

## Falhas

Se o arquivo não for uma imagem ou estiver corrompido, o caso de uso devolve `ImagemFailure`, com a mensagem "Não foi possível usar esta foto. Tente tirar outra."

## Relato sem duplicar

O mesmo relato não pode ser gravado duas vezes, por exemplo quando a pessoa toca duas vezes em "Enviar" ou quando a fila offline (#29) reenvia depois de uma falha.

### Identificador

O `IdentificadorRelato` é o SHA-256 da foto já tratada. Tratar a mesma foto duas vezes dá o mesmo resultado, então a mesma foto tem sempre o mesmo identificador.

A localização e o horário ficam de fora de propósito: o GPS muda alguns metros entre uma tentativa e outra, e o horário muda a cada toque. Com eles, o mesmo relato ganharia identificadores diferentes.

Relatos com fotos diferentes do mesmo fogo são ocorrências distintas. Quem junta esses relatos é o agrupamento da #24 ([`agrupamento-relatos.md`](agrupamento-relatos.md)).

### Antes de gravar

1. `RelatoJaEnviado` confere no registro do celular se o identificador já foi enviado. Se foi, o envio para ali.
2. O relato é gravado no Firestore com o identificador como **id do documento**, só se ele ainda não existir. Assim, o servidor também recusa a segunda gravação, inclusive quando dois toques chegam juntos.
3. Depois que o Firebase confirma, `RegistrarEnvio` guarda o identificador no celular.

O registro guarda os 200 envios mais recentes. Se não der para ler o registro, o app deixa enviar: é melhor deixar o Firestore recusar o documento repetido do que perder um relato.

## Para as outras issues

* **#12 (fluxo "Estou vendo fumaça"):** depois de tirar a foto, chame o `prepararFotoProvider` com os bytes da câmera e guarde a `Foto` devolvida:

  ```dart
  final resultado = await ref.read(prepararFotoProvider)(bytesDaCamera);
  ```

  Mostre a prévia com a foto tratada (`Image.memory(foto.bytes)`), para a pessoa ver exatamente o que vai ser enviado.
* **#26 (envio ao Firebase) e #29 (fila offline):** envie ou guarde só a `Foto` tratada, nunca os bytes originais da câmera. Guarde o `IdentificadorRelato` junto com o item da fila e siga os passos de "Antes de gravar":

  ```dart
  final id = IdentificadorRelato.daFoto(foto);
  if ((await ref.read(relatoJaEnviadoProvider)(id)).getOrThrow()) return;
  // grava no Firestore usando id.valor como id do documento
  await ref.read(registrarEnvioProvider)(id);
  ```
* **#12:** desative o botão "Enviar" enquanto o envio está em andamento.
