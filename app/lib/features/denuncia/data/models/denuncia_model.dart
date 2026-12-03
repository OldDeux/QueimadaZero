import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/relato_fumaca.dart';
import '../../domain/entities/relato_pendente.dart';

/// Monta os documentos do relato no formato que as regras do Firestore
/// esperam (`firestore.rules`, issue #8).
///
/// * `denuncias/{hash}`: o relato completo, com a foto em bytes e o horário
///   de recebimento do servidor. Só o app cria, ninguém lê.
/// * `ocorrencias/{hash}`: só hash, localização e horário, para leitura
///   (agrupamento, #24).
///
/// Nenhum dos dois leva o UID nem qualquer dado de quem relatou.
abstract final class DenunciaModel {
  static const colecaoDenuncias = 'denuncias';
  static const colecaoOcorrencias = 'ocorrencias';

  /// Limite das regras para a descrição.
  static const limiteDescricao = 200;

  /// Campos que a ocorrência repete da denúncia. As regras conferem que são
  /// iguais nos dois documentos.
  static Map<String, Object> ocorrencia(RelatoPendente relato) => {
    // O hash de segurança: SHA-256 da foto. As regras conferem que ele bate
    // com os bytes enviados, e ele também é o id dos dois documentos.
    'hash': relato.id.valor,
    'localizacao': GeoPoint(relato.latitude, relato.longitude),
    'registradaEm': Timestamp.fromDate(relato.criadoEm),
  };

  static Map<String, Object> denuncia(RelatoPendente relato) {
    final descricao = relato.descricao?.trim();
    return {
      ...ocorrencia(relato),
      'recebidaEm': FieldValue.serverTimestamp(),
      if (descricao != null && descricao.isNotEmpty)
        'descricao': descricao.length > limiteDescricao
            ? descricao.substring(0, limiteDescricao)
            : descricao,
      // A foto já foi comprimida para até 500 KiB e está sem EXIF (#27).
      'foto': Blob(relato.foto.bytes),
    };
  }

  /// Lê uma ocorrência de outra pessoa para o agrupamento (#24). Devolve
  /// `null` se o documento não tiver o formato esperado.
  static RelatoFumaca? relatoDaOcorrencia(
    String id,
    Map<String, dynamic> dados,
  ) {
    final localizacao = dados['localizacao'];
    final registradaEm = dados['registradaEm'];
    if (localizacao is! GeoPoint || registradaEm is! Timestamp) return null;
    return RelatoFumaca(
      id: id,
      latitude: localizacao.latitude,
      longitude: localizacao.longitude,
      enviadoEm: registradaEm.toDate(),
    );
  }
}
