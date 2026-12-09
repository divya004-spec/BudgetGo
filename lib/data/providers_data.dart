import '../models/travel_provider.dart';

/// Real travel companies / bodies. We only store what is publicly known and
/// link to the official websites. No phone numbers are invented: travellers
/// use the official website for enquiries.
const List<TravelProvider> kProviders = [
  TravelProvider(
    id: 'veenaworld',
    name: 'Veena World',
    type: ProviderType.nationalOperator,
    tagline: 'Large Indian tour operator with group departures',
    about:
        'Veena World is one of India\'s best-known tour operators, running '
        'escorted group tours across India and abroad, including a range of '
        'Maharashtra packages.',
    website: 'https://www.veenaworld.com',
    specialities: ['Escorted group tours', 'Maharashtra', 'Family holidays'],
  ),
  TravelProvider(
    id: 'kesari',
    name: 'Kesari Tours',
    type: ProviderType.nationalOperator,
    tagline: 'Escorted group tours, popular with families',
    about:
        'Kesari Tours is a major Indian operator known for escorted group '
        'tours within India and overseas. Check the website for the latest '
        'departures and prices.',
    website: 'https://www.kesari.in',
    specialities: ['Group tours', 'Family holidays', 'India & overseas'],
  ),
  TravelProvider(
    id: 'treksandtrails',
    name: 'Treks and Trails India',
    type: ProviderType.smallOperator,
    tagline: 'Budget treks, camping and weekend trips from Mumbai',
    about:
        'A small adventure operator running low-cost one-day treks, camping '
        'nights and cycling rides around Mumbai and Maharashtra. Great when '
        'your budget is tight.',
    website: 'https://www.treksandtrails.org',
    specialities: ['Treks', 'Camping', 'Weekend trips'],
  ),
  TravelProvider(
    id: 'flamingo',
    name: 'Flamingo Travels',
    type: ProviderType.smallOperator,
    tagline: 'Custom weekend getaways and itineraries',
    about:
        'Flamingo Travels (Flamingo Transworld Pvt. Ltd.) builds custom '
        'itineraries and weekend getaways. Its own blog publishes budget '
        'ranges for popular Mumbai weekend destinations.',
    website: 'https://www.flamingotravels.co.in',
    specialities: ['Custom itineraries', 'Weekend getaways'],
  ),
  TravelProvider(
    id: 'mtdc',
    name: 'MTDC Resorts',
    type: ProviderType.government,
    tagline: 'Maharashtra Tourism Development Corporation resorts',
    about:
        'MTDC is the Government of Maharashtra\'s tourism corporation. It '
        'runs resorts at Matheran, Tarkarli, Ganpatipule, Bhandardara and '
        'many other destinations, bookable on the official website.',
    website: 'https://www.mtdc.co',
    specialities: ['Government resorts', 'Stays', 'Maharashtra'],
  ),
];

TravelProvider? providerById(String id) {
  for (final p in kProviders) {
    if (p.id == id) return p;
  }
  return null;
}

/// Price-comparison sites shown on the trip details screen.
const Map<String, String> kComparisonSites = {
  'Thrillophilia': 'https://www.thrillophilia.com',
  'TravelTriangle': 'https://traveltriangle.com',
};
