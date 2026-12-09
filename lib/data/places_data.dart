import '../models/place.dart';

/// Id used when the traveller has no fixed destination in mind.
const String kAnywhereId = 'anywhere';

const Place kAnywhere = Place(
  id: kAnywhereId,
  name: 'Anywhere nearby',
  region: 'Show me everything',
  lat: 0,
  lng: 0,
);

/// Cities / destinations with approximate coordinates.
const List<Place> kPlaces = [
  // ---- Starting cities ----
  Place(
    id: 'mumbai',
    name: 'Mumbai',
    region: 'Maharashtra',
    lat: 19.0760,
    lng: 72.8777,
    canStart: true,
  ),
  Place(
    id: 'thane',
    name: 'Thane',
    region: 'Maharashtra',
    lat: 19.2183,
    lng: 72.9781,
    canStart: true,
  ),
  Place(
    id: 'navimumbai',
    name: 'Navi Mumbai',
    region: 'Maharashtra',
    lat: 19.0330,
    lng: 73.0297,
    canStart: true,
  ),
  Place(
    id: 'pune',
    name: 'Pune',
    region: 'Maharashtra',
    lat: 18.5204,
    lng: 73.8567,
    canStart: true,
  ),
  Place(
    id: 'nashik',
    name: 'Nashik',
    region: 'Maharashtra',
    lat: 19.9975,
    lng: 73.7898,
    canStart: true,
  ),
  Place(
    id: 'nagpur',
    name: 'Nagpur',
    region: 'Maharashtra',
    lat: 21.1458,
    lng: 79.0882,
    canStart: true,
  ),
  Place(
    id: 'kolhapur',
    name: 'Kolhapur',
    region: 'Maharashtra',
    lat: 16.7050,
    lng: 74.2433,
    canStart: true,
  ),
  // ---- Destinations ----
  Place(
    id: 'lonavala',
    name: 'Lonavala',
    region: 'Pune district',
    lat: 18.7546,
    lng: 73.4062,
  ),
  Place(
    id: 'matheran',
    name: 'Matheran',
    region: 'Raigad',
    lat: 18.9867,
    lng: 73.2672,
  ),
  Place(
    id: 'alibaug',
    name: 'Alibaug',
    region: 'Raigad',
    lat: 18.6414,
    lng: 72.8722,
  ),
  Place(
    id: 'karjat',
    name: 'Karjat',
    region: 'Raigad',
    lat: 18.9107,
    lng: 73.3236,
  ),
  Place(
    id: 'igatpuri',
    name: 'Igatpuri',
    region: 'Nashik district',
    lat: 19.6953,
    lng: 73.5622,
  ),
  Place(
    id: 'karnala',
    name: 'Karnala',
    region: 'Raigad',
    lat: 18.8913,
    lng: 73.1214,
  ),
  Place(
    id: 'kothaligad',
    name: 'Kothaligad (Peth)',
    region: 'Raigad',
    lat: 18.9857,
    lng: 73.3787,
  ),
  Place(
    id: 'kalsubai',
    name: 'Kalsubai (Bari)',
    region: 'Ahmednagar',
    lat: 19.5987,
    lng: 73.7096,
  ),
  Place(
    id: 'bhandardara',
    name: 'Bhandardara',
    region: 'Ahmednagar',
    lat: 19.5322,
    lng: 73.7549,
  ),
  Place(
    id: 'pawna',
    name: 'Pawna Lake',
    region: 'Pune district',
    lat: 18.6700,
    lng: 73.5000,
  ),
  Place(
    id: 'kaas',
    name: 'Kaas Plateau & Thoseghar',
    region: 'Satara',
    lat: 17.7213,
    lng: 73.8219,
  ),
  Place(
    id: 'mahabaleshwar',
    name: 'Mahabaleshwar',
    region: 'Satara',
    lat: 17.9237,
    lng: 73.6586,
  ),
  Place(
    id: 'ashtavinayak',
    name: 'Ashtavinayak circuit',
    region: 'Pune district',
    lat: 18.2833,
    lng: 74.3333,
  ),
  Place(
    id: 'tadoba',
    name: 'Tadoba',
    region: 'Chandrapur',
    lat: 20.2090,
    lng: 79.3370,
  ),
  Place(
    id: 'tarkarli',
    name: 'Tarkarli',
    region: 'Sindhudurg',
    lat: 16.0236,
    lng: 73.4687,
  ),
  Place(
    id: 'ganpatipule',
    name: 'Ganpatipule',
    region: 'Ratnagiri',
    lat: 17.1456,
    lng: 73.2680,
  ),
  Place(id: 'goa', name: 'Goa', region: 'Goa', lat: 15.4909, lng: 73.8278),
];

Place? placeById(String id) {
  for (final p in kPlaces) {
    if (p.id == id) return p;
  }
  return null;
}

List<Place> get kOrigins => kPlaces.where((p) => p.canStart).toList();
