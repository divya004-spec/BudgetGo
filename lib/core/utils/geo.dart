import 'dart:math' as math;

/// Straight-line distance between two coordinates in kilometres.
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const earthRadiusKm = 6371.0;
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusKm * c;
}

double _rad(double deg) => deg * math.pi / 180.0;

/// Roads are rarely straight, so we inflate the straight-line distance
/// by 25% to approximate the driving distance.
const double roadFactor = 1.25;

int approxRoadKm(double lat1, double lon1, double lat2, double lon2) =>
    (haversineKm(lat1, lon1, lat2, lon2) * roadFactor).round();
