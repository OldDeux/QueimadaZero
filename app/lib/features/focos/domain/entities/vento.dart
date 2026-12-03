/// Vento medido no lugar da busca, junto com os focos (#25).
final class Vento {
  const Vento({required this.velocidadeKmh, required this.direcaoGraus});

  /// Velocidade a 10 m do chão.
  final double velocidadeKmh;

  /// De onde o vento vem, em graus (0 = norte, 90 = leste), como na
  /// meteorologia. A fumaça vai para o lado oposto.
  final double direcaoGraus;

  /// Para onde o vento leva a fumaça, em graus.
  double get rumoDaFumaca => (direcaoGraus + 180) % 360;

  /// "norte", "nordeste"... de onde o vento vem.
  String get origem => const [
    'norte',
    'nordeste',
    'leste',
    'sudeste',
    'sul',
    'sudoeste',
    'oeste',
    'noroeste',
  ][((direcaoGraus % 360) / 45).round() % 8];
}
