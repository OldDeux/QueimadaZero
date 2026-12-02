import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:queimada_zero/core/error/exceptions.dart';
import 'package:queimada_zero/core/error/failures.dart';
import 'package:queimada_zero/core/result.dart';
import 'package:queimada_zero/features/denuncia/data/datasources/processador_imagem_datasource.dart';
import 'package:queimada_zero/features/denuncia/data/repositories/foto_repository_impl.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/foto.dart';
import 'package:queimada_zero/features/denuncia/domain/entities/identificador_relato.dart';
import 'package:queimada_zero/features/denuncia/domain/usecases/preparar_foto.dart';

/// Foto de celular de mentira: um degradê com o EXIF que uma câmera grava.
Uint8List fotoDeCelular({
  int largura = 4000,
  int altura = 3000,
  int orientacao = 1,
}) {
  final imagem = img.Image(width: largura, height: altura);
  for (final pixel in imagem) {
    pixel
      ..r = pixel.x * 255 ~/ largura
      ..g = pixel.y * 255 ~/ altura
      ..b = 120;
  }
  imagem.exif.imageIfd
    ..make = 'Motorola'
    ..model = 'Moto G Teste'
    ..orientation = orientacao;
  imagem.exif.gpsIfd
    ..gpsLatitudeRef = 'S'
    ..gpsLatitude = 12.97111
    ..gpsLongitudeRef = 'W'
    ..gpsLongitude = 38.51083;
  return img.encodeJpg(imagem, quality: 95);
}

bool _contem(Uint8List bytes, String texto) =>
    latin1.decode(bytes, allowInvalid: true).contains(texto);

void main() {
  test('a foto de teste tem o EXIF de uma câmera', () {
    final original = fotoDeCelular(largura: 400, altura: 300);

    expect(_contem(original, 'Moto G Teste'), isTrue);
    expect(
      img.decodeJpg(original)!.exif.gpsIfd.gpsLatitude,
      closeTo(12.97, 0.01),
    );
  });

  test('tira a localização, o modelo do celular e todo o EXIF', () {
    final foto = processarFoto(fotoDeCelular());

    final lida = img.decodeJpg(foto.bytes)!;
    expect(lida.exif.isEmpty, isTrue);
    expect(_contem(foto.bytes, 'Exif'), isFalse);
    expect(_contem(foto.bytes, 'Moto G Teste'), isFalse);
    expect(_contem(foto.bytes, 'Motorola'), isFalse);
  });

  test('reduz o lado maior para 1600 px e fica abaixo de 500 KB', () {
    final original = fotoDeCelular();
    final foto = processarFoto(original);

    expect((foto.largura, foto.altura), (1600, 1200));
    expect(foto.tamanhoBytes, lessThanOrEqualTo(tamanhoAlvoBytes));
    expect(foto.tamanhoBytes, lessThan(original.length));
  });

  test('foto cheia de detalhes encolhe até caber em 500 KiB', () {
    // Ruído não comprime: na qualidade 50 e com 1600 px passa de 500 KiB.
    final ruido = img.Image(width: 1600, height: 1200);
    var semente = 7;
    for (final pixel in ruido) {
      semente = (semente * 1103515245 + 12345) & 0x7fffffff;
      pixel
        ..r = semente & 0xff
        ..g = (semente >> 8) & 0xff
        ..b = (semente >> 16) & 0xff;
    }
    final original = img.encodeJpg(ruido, quality: 95);
    expect(
      img.encodeJpg(ruido, quality: qualidadesJpeg.last).length,
      greaterThan(tamanhoAlvoBytes),
    );

    final foto = processarFoto(original);

    expect(foto.tamanhoBytes, lessThanOrEqualTo(tamanhoAlvoBytes));
    expect(foto.largura, lessThan(1600));
    expect(foto.largura / foto.altura, closeTo(4 / 3, 0.01));
  });

  test('aplica a rotação antes de apagar o EXIF', () {
    // Orientação 6: o celular estava em pé e a foto precisa girar 90°.
    final foto = processarFoto(
      fotoDeCelular(largura: 2000, altura: 1000, orientacao: 6),
    );

    expect((foto.largura, foto.altura), (800, 1600));
  });

  test('não aumenta uma foto pequena', () {
    final foto = processarFoto(fotoDeCelular(largura: 800, altura: 600));

    expect((foto.largura, foto.altura), (800, 600));
    expect(img.decodeJpg(foto.bytes)!.exif.isEmpty, isTrue);
  });

  test('aceita outros formatos e sempre devolve JPEG', () {
    final png = img.encodePng(img.Image(width: 300, height: 200));

    final foto = processarFoto(png);

    expect(img.JpegDecoder().isValidFile(foto.bytes), isTrue);
  });

  test('tratar a mesma foto duas vezes dá o mesmo identificador', () {
    // O identificador contra envio duplicado (#28) depende disso.
    final original = fotoDeCelular(largura: 1000, altura: 750);

    expect(
      IdentificadorRelato.daFoto(processarFoto(original)),
      IdentificadorRelato.daFoto(processarFoto(original)),
    );
  });

  test('arquivo que não é imagem vira ImagemException', () {
    expect(
      () => processarFoto(Uint8List.fromList(utf8.encode('não é foto'))),
      throwsA(isA<ImagemException>()),
    );
  });

  test('o caso de uso processa fora da interface e devolve a foto', () async {
    const repositorio = FotoRepositoryImpl(ImagePackageProcessador());

    final resultado = await const PrepararFoto(repositorio)(
      fotoDeCelular(largura: 400, altura: 300),
    );

    final foto = (resultado as Success<Foto>).value;
    expect((foto.largura, foto.altura), (400, 300));
  });

  test('foto inválida vira ImagemFailure', () async {
    const repositorio = FotoRepositoryImpl(ImagePackageProcessador());

    final resultado = await repositorio.preparar(Uint8List(10));

    expect((resultado as Failed).failure, isA<ImagemFailure>());
  });
}
