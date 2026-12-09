import '../core/utils/format.dart';
import '../core/utils/geo.dart';
import '../data/places_data.dart';
import '../data/providers_data.dart';
import '../data/trips_data.dart';
import '../models/place.dart';
import '../models/search_query.dart';
import '../models/travel_provider.dart';
import '../models/trip.dart';

enum BudgetMatch { within, slightlyOver, over, unknown }

enum SortMode { bestMatch, priceLow, distance }

/// A trip evaluated against one traveller's requirements.
class TripResult {
  final Trip trip;
  final TravelProvider provider;
  final Place destination;

  /// Approximate road distance from the traveller's starting city.
  final int distanceKm;

  /// Per-person cost after adjusting transport for the starting city.
  final CostBreakdown perPerson;
  final int travellers;
  final double total;

  /// Budget left after this trip (negative when over). null = no budget set.
  final double? remaining;
  final BudgetMatch match;
  final double score;

  /// True when transport was re-estimated for a different starting city.
  final bool originAdjusted;

  const TripResult({
    required this.trip,
    required this.provider,
    required this.destination,
    required this.distanceKm,
    required this.perPerson,
    required this.travellers,
    required this.total,
    required this.remaining,
    required this.match,
    required this.score,
    required this.originAdjusted,
  });

  double get perPersonTotal => perPerson.total;

  /// Category -> total for the whole group.
  Map<String, double> get groupBreakdown => perPerson.times(travellers).toMap();
}

class TripSearchService {
  /// A trip up to 10% above the budget is shown as "slightly over".
  static const double slightlyOverTolerance = 0.10;

  static int distanceBetween(String originId, String destinationId) {
    final a = placeById(originId);
    final b = placeById(destinationId);
    if (a == null || b == null) return 0;
    return approxRoadKm(a.lat, a.lng, b.lat, b.lng);
  }

  /// Works out the cost, distance and budget fit of [trip] for [query].
  static TripResult? evaluate(Trip trip, SearchQuery query) {
    final destination = placeById(trip.destinationId);
    final provider = providerById(trip.providerId);
    if (destination == null || provider == null) return null;

    final distance = distanceBetween(query.originId, trip.destinationId);

    // Transport scales with how far the traveller starts from the
    // operator's reference departure city.
    final refDistance = distanceBetween(
      trip.referenceOriginId,
      trip.destinationId,
    );
    var perPerson = trip.perPerson;
    var adjusted = false;
    if (query.originId != trip.referenceOriginId) {
      final ratio = refDistance <= 0
          ? 1.0
          : (distance / refDistance).clamp(0.35, 3.0).toDouble();
      perPerson = trip.perPerson.withTransport(
        roundToStep(trip.perPerson.transport * ratio, 50),
      );
      adjusted = true;
    }

    final total = perPerson.total * query.travellers;
    final budget = query.totalBudget;

    BudgetMatch match;
    double? remaining;
    if (budget == null) {
      match = BudgetMatch.unknown;
      remaining = null;
    } else {
      remaining = budget - total;
      if (total <= budget) {
        match = BudgetMatch.within;
      } else if (total <= budget * (1 + slightlyOverTolerance)) {
        match = BudgetMatch.slightlyOver;
      } else {
        match = BudgetMatch.over;
      }
    }

    return TripResult(
      trip: trip,
      provider: provider,
      destination: destination,
      distanceKm: distance,
      perPerson: perPerson,
      travellers: query.travellers,
      total: total,
      remaining: remaining,
      match: match,
      score: _score(match, total, budget, distance, query.maxDistanceKm),
      originAdjusted: adjusted,
    );
  }

  /// Ranking score (higher = better):
  ///  - budget fit: 100 within, 60 slightly over, 0 over
  ///  - budget use: up to 20 points for spending most of the budget
  ///  - distance: up to 20 points for being closer
  static double _score(
    BudgetMatch match,
    double total,
    double? budget,
    int distanceKm,
    int maxDistanceKm,
  ) {
    var score = 0.0;
    switch (match) {
      case BudgetMatch.within:
        score += 100;
        break;
      case BudgetMatch.slightlyOver:
        score += 60;
        break;
      case BudgetMatch.over:
        score += 0;
        break;
      case BudgetMatch.unknown:
        score += 50;
        break;
    }
    if (budget != null && budget > 0) {
      final use = (total / budget).clamp(0.0, 1.0).toDouble();
      score += use * 20;
    }
    final maxD = maxDistanceKm <= 0 ? 1 : maxDistanceKm;
    final closeness = (1 - distanceKm / maxD).clamp(0.0, 1.0).toDouble();
    score += closeness * 20;
    return score;
  }

  /// All trips for the query, evaluated and ranked.
  ///
  /// - A chosen destination overrides the distance limit.
  /// - Trips more than 10% over budget are hidden unless [includeOver].
  static List<TripResult> search(
    SearchQuery query, {
    bool includeOver = false,
    SortMode sort = SortMode.bestMatch,
    TripCategory? category,
    String? providerId,
  }) {
    final results = <TripResult>[];
    for (final trip in kTrips) {
      if (category != null && trip.category != category) continue;
      if (providerId != null && trip.providerId != providerId) continue;
      final wantsDestination =
          query.destinationId != null && query.destinationId != kAnywhereId;
      if (wantsDestination && trip.destinationId != query.destinationId) {
        continue;
      }
      final r = evaluate(trip, query);
      if (r == null) continue;
      if (!wantsDestination && r.distanceKm > query.maxDistanceKm) continue;
      if (!includeOver && r.match == BudgetMatch.over) continue;
      results.add(r);
    }
    sortResults(results, sort);
    return results;
  }

  static void sortResults(List<TripResult> results, SortMode sort) {
    switch (sort) {
      case SortMode.bestMatch:
        results.sort((a, b) => b.score.compareTo(a.score));
        break;
      case SortMode.priceLow:
        results.sort((a, b) => a.total.compareTo(b.total));
        break;
      case SortMode.distance:
        results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        break;
    }
  }

  /// Cheapest trip for the traveller's group, ignoring budget and distance.
  /// Used to suggest an alternative when nothing fits.
  static TripResult? cheapest(SearchQuery query) {
    final open = SearchQuery(
      originId: query.originId,
      travellers: query.travellers,
      maxDistanceKm: 100000,
    );
    final all = search(open, includeOver: true, sort: SortMode.priceLow);
    return all.isEmpty ? null : all.first;
  }

  /// Human-readable summary line, e.g. "₹10,000 total · ₹2,500 per person".
  static String budgetSummary(SearchQuery q) {
    final total = q.totalBudget;
    final pp = q.perPersonBudget;
    if (total == null || pp == null) return 'No budget set';
    return '${formatInr(total)} total · ${formatInr(pp)} per person';
  }

  /// Destinations that have at least one trip (for the destination picker).
  static List<Place> destinationsWithTrips() {
    final ids = kTrips.map((t) => t.destinationId).toSet();
    final list = <Place>[];
    for (final p in kPlaces) {
      if (ids.contains(p.id)) list.add(p);
    }
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }
}
