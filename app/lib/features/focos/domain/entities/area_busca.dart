/// Região em volta de um ponto onde os focos são buscados.
final class AreaBusca {
  const AreaBusca({
    required this.latitude,
    required this.longitude,
    this.raioKm = raioPadraoKm,
  });

  /// Cria a área em volta de uma posição arredondada em [passoGraus].
  ///
  /// Assim, andar alguns metros não muda a área e não gera uma nova
  /// consulta ao INPE. O passo de 0,05° tem cerca de 5,5 km.
  factory AreaBusca.emVoltaDe(
    double latitude,
    double longitude, {
    double raioKm = raioPadraoKm,
  }) {
    double arredondar(double grau) => double.parse(
      ((grau / passoGraus).round() * passoGraus).toStringAsFixed(2),
    );
    return AreaBusca(
      latitude: arredondar(latitude),
      longitude: arredondar(longitude),
      raioKm: raioKm,
    );
  }

  /// Bem maior que o raio do alerta (10 km), para o centro arredondado
  /// sempre cobrir quem está perto da borda.
  static const raioPadraoKm = 30.0;

  static const passoGraus = 0.05;

  final double latitude;
  final double longitude;
  final double raioKm;

  @override
  bool operator ==(Object other) =>
      other is AreaBusca &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.raioKm == raioKm;

  @override
  int get hashCode => Object.hash(latitude, longitude, raioKm);

  @override
  String toString() => 'AreaBusca($latitude, $longitude, ${raioKm}km)';
}
