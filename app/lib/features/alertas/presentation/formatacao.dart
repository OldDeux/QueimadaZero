/// Textos de distância e horário dos alertas, no padrão brasileiro.
abstract final class Formatacao {
  /// "800 m" abaixo de 1 km e "3,2 km" a partir disso.
  static String distancia(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  /// "14:26".
  static String hora(DateTime momento) {
    final local = momento.toLocal();
    return '${_doisDigitos(local.hour)}:${_doisDigitos(local.minute)}';
  }

  /// "Hoje, 14:26", "Ontem, 18:10" ou "02/09, 17:40".
  static String dia(DateTime momento, {DateTime? agora}) {
    final local = momento.toLocal();
    final hoje = _semHora(agora ?? DateTime.now());
    final diferenca = hoje.difference(_semHora(local)).inDays;
    final prefixo = switch (diferenca) {
      0 => 'Hoje',
      1 => 'Ontem',
      _ => '${_doisDigitos(local.day)}/${_doisDigitos(local.month)}',
    };
    return '$prefixo, ${hora(local)}';
  }

  static DateTime _semHora(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _doisDigitos(int n) => n.toString().padLeft(2, '0');
}
