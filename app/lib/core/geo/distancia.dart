import 'dart:math' as math;

const _raioDaTerraKm = 6371.0;

/// Distância em linha reta, em km, entre dois pontos do globo.
///
/// Usa a fórmula de haversine, que considera a curvatura da Terra e tem
/// erro bem menor que 1% nas distâncias que importam para os alertas.
double distanciaEmKm(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  double radianos(double graus) => graus * math.pi / 180;

  final dLat = radianos(latitude2 - latitude1);
  final dLon = radianos(longitude2 - longitude1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(radianos(latitude1)) *
          math.cos(radianos(latitude2)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _raioDaTerraKm * math.asin(math.sqrt(a));
}

/// Ponto a [km] de distância do ponto de partida, andando no [rumoGraus]
/// (0 = norte, 90 = leste).
({double latitude, double longitude}) pontoADistancia(
  double latitude,
  double longitude,
  double rumoGraus,
  double km,
) {
  double radianos(double graus) => graus * math.pi / 180;
  double graus(double radianos) => radianos * 180 / math.pi;

  final angulo = km / _raioDaTerraKm;
  final rumo = radianos(rumoGraus);
  final lat1 = radianos(latitude);
  final lon1 = radianos(longitude);
  final lat2 = math.asin(
    math.sin(lat1) * math.cos(angulo) +
        math.cos(lat1) * math.sin(angulo) * math.cos(rumo),
  );
  final lon2 =
      lon1 +
      math.atan2(
        math.sin(rumo) * math.sin(angulo) * math.cos(lat1),
        math.cos(angulo) - math.sin(lat1) * math.sin(lat2),
      );
  return (latitude: graus(lat2), longitude: graus(lon2));
}

/// Menor distância, em km, de um ponto até o trecho reto entre o início e o
/// fim.
///
/// Mede até pontos a cada 100 m do trecho, o que basta para os alertas e
/// evita a matemática de geodésicas.
double distanciaAteTrechoKm(
  double latitude,
  double longitude, {
  required ({double latitude, double longitude}) inicio,
  required ({double latitude, double longitude}) fim,
}) {
  final comprimento = distanciaEmKm(
    inicio.latitude,
    inicio.longitude,
    fim.latitude,
    fim.longitude,
  );
  final passos = math.max(1, (comprimento / 0.1).ceil());
  var menor = double.infinity;
  for (var i = 0; i <= passos; i++) {
    final t = i / passos;
    final d = distanciaEmKm(
      latitude,
      longitude,
      inicio.latitude + (fim.latitude - inicio.latitude) * t,
      inicio.longitude + (fim.longitude - inicio.longitude) * t,
    );
    if (d < menor) menor = d;
  }
  return menor;
}
