/// Como o celular avisa quando chega um alerta.
final class PreferenciasAlerta {
  const PreferenciasAlerta({this.som = true, this.vibracao = true});

  /// O alerta toca um som. Começa ligado, porque o alerta é a função mais
  /// importante do app e precisa chegar com o celular no bolso.
  final bool som;
  final bool vibracao;

  PreferenciasAlerta copyWith({bool? som, bool? vibracao}) =>
      PreferenciasAlerta(
        som: som ?? this.som,
        vibracao: vibracao ?? this.vibracao,
      );
}
