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
