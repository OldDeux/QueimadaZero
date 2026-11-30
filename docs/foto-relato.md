# Foto do relato

A foto do relato "Estou vendo fumaça" passa por um tratamento antes de ser enviada ou guardada na fila. O código fica em `app/lib/features/denuncia/`.

## Por que

* **Privacidade.** O relato é anônimo (#26). Mas a foto de um celular guarda metadados (EXIF): a localização exata, a data e o modelo do aparelho. Esses dados poderiam identificar quem relatou, então todos saem do arquivo. A localização do relato vai separada, só com o que a pessoa confirmou na tela.
* **Internet fraca.** Perto de uma queimada, a conexão costuma ser ruim. A foto de uma câmera de celular tem de 3 a 8 MB, e a foto tratada fica abaixo de 500 KB.

## O que é feito

1. **Rotação.** O celular grava no EXIF se a foto foi tirada em pé. A rotação é aplicada na imagem antes de apagar o EXIF, senão a foto ficaria deitada.
2. **Tamanho.** O lado maior é reduzido para 1600 px. Uma foto menor que isso não é aumentada.
3. **Metadados.** Todo o EXIF sai, inclusive a localização, a data, o modelo do celular e a miniatura.
4. **Compressão.** A foto vira JPEG com qualidade 80. Se passar de 500 KB, a qualidade cai para 70, 60 e 50, até caber.

O resultado é sempre um JPEG, mesmo que a foto original seja PNG ou outro formato.

O processamento usa o pacote `image`, em Dart puro, que funciona no Android e na web. Ele roda fora da thread da interface (`compute`), para a tela não travar enquanto a foto é tratada.

Os valores ficam em `processador_imagem_datasource.dart`: `ladoMaximoPx`, `tamanhoAlvoBytes` e `qualidadesJpeg`.

## Falhas

Se o arquivo não for uma imagem ou estiver corrompido, o caso de uso devolve `ImagemFailure`, com a mensagem "Não foi possível usar esta foto. Tente tirar outra."

## Para as outras issues

* **#12 (fluxo "Estou vendo fumaça"):** depois de tirar a foto, chame o `prepararFotoProvider` com os bytes da câmera e guarde a `Foto` devolvida:

  ```dart
  final resultado = await ref.read(prepararFotoProvider)(bytesDaCamera);
  ```

  Mostre a prévia com a foto tratada (`Image.memory(foto.bytes)`), para a pessoa ver exatamente o que vai ser enviado.
* **#26 (envio ao Firebase) e #29 (fila offline):** envie ou guarde só a `Foto` tratada, nunca os bytes originais da câmera.
