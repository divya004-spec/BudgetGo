/// A city / destination with coordinates (used for distance calculation).
class Place {
  final String id;
  final String name;
  final String region;
  final double lat;
  final double lng;

  /// Can this place be chosen as a starting location?
  final bool canStart;

  const Place({
    required this.id,
    required this.name,
    required this.region,
    required this.lat,
    required this.lng,
    this.canStart = false,
  });
}
