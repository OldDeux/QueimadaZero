import '../../domain/entities/foco.dart';

/// Converte os focos do INPE e do cache em [Foco].
abstract final class FocoModel {
  /// Lê um foco do GeoJSON do GeoServer do INPE.
  ///
  /// Lança [FormatException] quando falta um campo obrigatório.
  static Foco fromInpe(Map<String, dynamic> feature) {
    final propriedades = feature['properties'];
    if (propriedades is! Map<String, dynamic>) {
      throw const FormatException('Foco sem propriedades.');
    }
    final id = propriedades['foco_id'];
    final latitude = propriedades['latitude'];
    final longitude = propriedades['longitude'];
    final dataHora = propriedades['data_hora_gmt'];
    if (id is! String || latitude is! num || longitude is! num) {
      throw const FormatException('Foco sem id ou coordenadas.');
    }
    if (dataHora is! String) throw const FormatException('Foco sem data.');

    return Foco(
      id: id,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      risco: riscoDoInpe(propriedades['risco_fogo']),
      detectadoEm: DateTime.parse(dataHora),
      local: localDoInpe(propriedades['municipio'], propriedades['estado']),
      ocupacao: ocupacaoDoInpe(propriedades['vegetacao']),
    );
  }

  /// Converte a classe de vegetação do INPE em [OcupacaoSolo].
  ///
  /// O INPE junta as áreas urbanas com corpos d'água, solo exposto e
  /// mineração numa classe só. Como fogo em água não existe, um foco nessa
  /// classe é tratado como área urbana ou construída.
  static OcupacaoSolo ocupacaoDoInpe(Object? vegetacao) {
    if (vegetacao is! String || vegetacao.trim().isEmpty) {
      return OcupacaoSolo.desconhecida;
    }
    final classe = vegetacao.toLowerCase();
    if (classe.contains('urbana')) return OcupacaoSolo.urbana;
    if (classe.contains('agricultura') || classe.contains('pastage')) {
      return OcupacaoSolo.rural;
    }
    return OcupacaoSolo.vegetacaoNativa;
  }

  /// Converte o risco de fogo do INPE, de 0 a 1, usando as faixas do
  /// próprio INPE. As faixas "mínimo" e "baixo" viram [NivelRisco.baixo].
  /// O valor -999, que o INPE usa quando não calculou o risco, vira
  /// [NivelRisco.desconhecido].
  static NivelRisco riscoDoInpe(Object? valor) {
    if (valor is! num || valor < 0 || valor > 1) return NivelRisco.desconhecido;
    if (valor <= 0.4) return NivelRisco.baixo;
    if (valor <= 0.7) return NivelRisco.moderado;
    if (valor <= 0.95) return NivelRisco.alto;
    return NivelRisco.critico;
  }

  /// "Lauro de Freitas, BA" a partir de "LAURO DE FREITAS" e "BAHIA".
  static String? localDoInpe(Object? municipio, Object? estado) {
    if (municipio is! String || municipio.trim().isEmpty) return null;
    final nome = _capitalizar(municipio.trim());
    final sigla = estado is String
        ? _siglas[estado.trim().toUpperCase()]
        : null;
    return sigla == null ? nome : '$nome, $sigla';
  }

  static const _minusculas = {'da', 'das', 'de', 'do', 'dos', 'e'};

  static String _capitalizar(String texto) {
    final palavras = texto.toLowerCase().split(RegExp(r'\s+'));
    return [
      for (final (i, palavra) in palavras.indexed)
        if (palavra.isEmpty || (i > 0 && _minusculas.contains(palavra)))
          palavra
        else
          palavra[0].toUpperCase() + palavra.substring(1),
    ].join(' ');
  }

  static const _siglas = {
    'ACRE': 'AC',
    'ALAGOAS': 'AL',
    'AMAPÁ': 'AP',
    'AMAZONAS': 'AM',
    'BAHIA': 'BA',
    'CEARÁ': 'CE',
    'DISTRITO FEDERAL': 'DF',
    'ESPÍRITO SANTO': 'ES',
    'GOIÁS': 'GO',
    'MARANHÃO': 'MA',
    'MATO GROSSO': 'MT',
    'MATO GROSSO DO SUL': 'MS',
    'MINAS GERAIS': 'MG',
    'PARÁ': 'PA',
    'PARAÍBA': 'PB',
    'PARANÁ': 'PR',
    'PERNAMBUCO': 'PE',
    'PIAUÍ': 'PI',
    'RIO DE JANEIRO': 'RJ',
    'RIO GRANDE DO NORTE': 'RN',
    'RIO GRANDE DO SUL': 'RS',
    'RONDÔNIA': 'RO',
    'RORAIMA': 'RR',
    'SANTA CATARINA': 'SC',
    'SÃO PAULO': 'SP',
    'SERGIPE': 'SE',
    'TOCANTINS': 'TO',
  };

  /// Formato salvo no cache.
  static Map<String, Object?> toJson(Foco foco) => {
    'id': foco.id,
    'latitude': foco.latitude,
    'longitude': foco.longitude,
    'risco': foco.risco.name,
    'detectadoEm': foco.detectadoEm.toIso8601String(),
    'local': foco.local,
    'ocupacao': foco.ocupacao.name,
  };

  static Foco fromJson(Map<String, dynamic> json) => Foco(
    id: json['id'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    risco: NivelRisco.values.byName(json['risco'] as String),
    detectadoEm: DateTime.parse(json['detectadoEm'] as String),
    local: json['local'] as String?,
    // O cache de antes da #23 não tem a ocupação.
    ocupacao:
        OcupacaoSolo.values.asNameMap()[json['ocupacao']] ??
        OcupacaoSolo.desconhecida,
  );
}
