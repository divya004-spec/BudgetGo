/// What the traveller typed on the Home screen.
class SearchQuery {
  final String originId;

  /// null = "anywhere nearby".
  final String? destinationId;

  /// null = just browsing (no budget set yet).
  final double? budgetAmount;

  /// true = [budgetAmount] is for the whole group, false = per person.
  final bool budgetIsTotal;
  final int travellers;
  final int maxDistanceKm;
  final DateTime? travelDate;

  const SearchQuery({
    required this.originId,
    this.destinationId,
    this.budgetAmount,
    this.budgetIsTotal = true,
    this.travellers = 2,
    this.maxDistanceKm = 400,
    this.travelDate,
  });

  double? get totalBudget {
    final b = budgetAmount;
    if (b == null) return null;
    return budgetIsTotal ? b : b * travellers;
  }

  double? get perPersonBudget {
    final t = totalBudget;
    if (t == null || travellers <= 0) return null;
    return t / travellers;
  }

  SearchQuery copyWith({
    String? originId,
    String? destinationId,
    bool clearDestination = false,
    double? budgetAmount,
    bool? budgetIsTotal,
    int? travellers,
    int? maxDistanceKm,
    DateTime? travelDate,
  }) {
    return SearchQuery(
      originId: originId ?? this.originId,
      destinationId: clearDestination
          ? null
          : (destinationId ?? this.destinationId),
      budgetAmount: budgetAmount ?? this.budgetAmount,
      budgetIsTotal: budgetIsTotal ?? this.budgetIsTotal,
      travellers: travellers ?? this.travellers,
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      travelDate: travelDate ?? this.travelDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'originId': originId,
    'destinationId': destinationId,
    'budgetAmount': budgetAmount,
    'budgetIsTotal': budgetIsTotal,
    'travellers': travellers,
    'maxDistanceKm': maxDistanceKm,
    'travelDate': travelDate?.toIso8601String(),
  };

  factory SearchQuery.fromJson(Map<String, dynamic> j) => SearchQuery(
    originId: j['originId'] as String,
    destinationId: j['destinationId'] as String?,
    budgetAmount: (j['budgetAmount'] as num?)?.toDouble(),
    budgetIsTotal: j['budgetIsTotal'] as bool? ?? true,
    travellers: j['travellers'] as int? ?? 2,
    maxDistanceKm: j['maxDistanceKm'] as int? ?? 400,
    travelDate: j['travelDate'] == null
        ? null
        : DateTime.parse(j['travelDate'] as String),
  );
}
