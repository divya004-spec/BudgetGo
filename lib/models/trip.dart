import '../core/utils/format.dart';

enum TripCategory { groupTour, trekCamping, stayGetaway, pilgrimage, wildlife }

extension TripCategoryLabel on TripCategory {
  String get label {
    switch (this) {
      case TripCategory.groupTour:
        return 'Group tours';
      case TripCategory.trekCamping:
        return 'Treks & camping';
      case TripCategory.stayGetaway:
        return 'Stays & getaways';
      case TripCategory.pilgrimage:
        return 'Pilgrimage';
      case TripCategory.wildlife:
        return 'Wildlife';
    }
  }
}

/// How trustworthy is the price? BudgetGo never presents an estimate as a
/// guaranteed booking price.
enum PriceKind { estimate, listed }

extension PriceKindLabel on PriceKind {
  String get label =>
      this == PriceKind.estimate ? 'Estimated price' : 'Operator-listed price';
}

/// Per-person cost split into the four budget categories.
class CostBreakdown {
  final double transport;
  final double stay;
  final double food;
  final double activities;

  const CostBreakdown({
    this.transport = 0,
    this.stay = 0,
    this.food = 0,
    this.activities = 0,
  });

  double get total => transport + stay + food + activities;

  CostBreakdown withTransport(double value) => CostBreakdown(
    transport: value,
    stay: stay,
    food: food,
    activities: activities,
  );

  CostBreakdown times(int n) => CostBreakdown(
    transport: transport * n,
    stay: stay * n,
    food: food * n,
    activities: activities * n,
  );

  /// Ordered category -> amount map (names match expense categories).
  Map<String, double> toMap() => {
    'Transport': transport,
    'Stay': stay,
    'Food': food,
    'Activities': activities,
  };
}

class Trip {
  final String id;
  final String title;
  final String destinationId;
  final String providerId;
  final TripCategory category;
  final int days;
  final int nights;
  final PriceKind priceKind;

  /// Per-person cost when departing from [referenceOriginId].
  final CostBreakdown perPerson;
  final String referenceOriginId;
  final String summary;
  final List<String> highlights;
  final List<String> inclusions;
  final List<String> exclusions;
  final String bestSeason;

  /// Where the name / price came from, shown honestly in the app.
  final String sourceNote;

  const Trip({
    required this.id,
    required this.title,
    required this.destinationId,
    required this.providerId,
    required this.category,
    required this.days,
    required this.nights,
    required this.priceKind,
    required this.perPerson,
    required this.referenceOriginId,
    required this.summary,
    required this.highlights,
    required this.inclusions,
    required this.exclusions,
    required this.bestSeason,
    required this.sourceNote,
  });

  String get durationLabel {
    if (nights == 0) return days <= 1 ? '1 day' : '$days days';
    return '${days}D / ${nights}N';
  }

  @override
  String toString() => 'Trip($title, ${formatInr(perPerson.total)})';
}
