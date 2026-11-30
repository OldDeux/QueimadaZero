import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/foto.dart';

/// Comprime fotos e tira os metadados delas.
abstract interface class ProcessadorImagemDataSource {
  /// Lança [ImagemException] quando a foto não pode ser lida.
  Future<Foto> comprimirSemMetadados(Uint8List original);
}

/// Processa a foto com o pacote `image`, em Dart puro, fora da thread da
/// interface para a tela não travar.
class ImagePackageProcessador implements ProcessadorImagemDataSource {
  const ImagePackageProcessador();

  @override
  Future<Foto> comprimirSemMetadados(Uint8List original) =>
      compute(processarFoto, original);
}

/// Lado maior da foto pronta. Dá para ver bem a fumaça e o fogo, e a foto
/// fica bem menor que os 4000 px de uma câmera de celular.
const ladoMaximoPx = 1600;

/// Tamanho que a foto deve ter no máximo, para enviar rápido com internet
/// fraca. Se ficar maior, a qualidade do JPEG diminui.
const tamanhoAlvoBytes = 500 * 1024;

/// Qualidades do JPEG, tentadas em ordem até a foto caber no
/// [tamanhoAlvoBytes]. A última é usada mesmo que não caiba.
const qualidadesJpeg = [80, 70, 60, 50];

/// Comprime a foto e devolve um JPEG sem metadados.
///
/// 1. Aplica a rotação indicada no EXIF, para a foto não ficar deitada
///    depois que a informação de rotação for apagada.
/// 2. Reduz o lado maior para [ladoMaximoPx].
/// 3. Apaga todo o EXIF: localização, data, modelo do celular e miniatura.
/// 4. Gera o JPEG, baixando a qualidade até caber no [tamanhoAlvoBytes].
///
/// É uma função de alto nível para rodar no `compute`.
Foto processarFoto(Uint8List original) {
  final img.Image? lida;
  try {
    lida = img.decodeImage(original);
  } catch (_) {
    throw const ImagemException('Não foi possível ler a foto.');
  }
  if (lida == null) {
    throw const ImagemException('Formato de foto não reconhecido.');
  }

  var imagem = img.bakeOrientation(lida);
  final ladoMaior = imagem.width > imagem.height ? imagem.width : imagem.height;
  if (ladoMaior > ladoMaximoPx) {
    imagem = imagem.width >= imagem.height
        ? img.copyResize(
            imagem,
            width: ladoMaximoPx,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            imagem,
            height: ladoMaximoPx,
            interpolation: img.Interpolation.average,
          );
  }
  imagem
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;

  late Uint8List bytes;
  for (final qualidade in qualidadesJpeg) {
    bytes = img.encodeJpg(imagem, quality: qualidade);
    if (bytes.length <= tamanhoAlvoBytes) break;
  }
  return Foto(bytes: bytes, largura: imagem.width, altura: imagem.height);
}
