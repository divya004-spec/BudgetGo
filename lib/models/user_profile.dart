const List<String> kTravelStyles = [
  'Budget backpacking',
  'Weekend getaways',
  'Trekking',
  'Beaches',
  'Wildlife',
  'Pilgrimage',
  'Family trips',
  'Friends group',
];

class SavedTraveller {
  final String id;
  final String name;
  final String relation;
  final String phone;

  const SavedTraveller({
    required this.id,
    required this.name,
    this.relation = '',
    this.phone = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'relation': relation,
    'phone': phone,
  };

  factory SavedTraveller.fromJson(Map<String, dynamic> j) => SavedTraveller(
    id: j['id'] as String,
    name: j['name'] as String,
    relation: j['relation'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
  );
}

class UserProfile {
  final String name;
  final String phone;
  final String homeCityId;
  final int defaultTravellers;
  final bool defaultBudgetIsTotal;
  final List<String> styles;

  const UserProfile({
    this.name = '',
    this.phone = '',
    this.homeCityId = 'mumbai',
    this.defaultTravellers = 2,
    this.defaultBudgetIsTotal = true,
    this.styles = const [],
  });

  UserProfile copyWith({
    String? name,
    String? phone,
    String? homeCityId,
    int? defaultTravellers,
    bool? defaultBudgetIsTotal,
    List<String>? styles,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      homeCityId: homeCityId ?? this.homeCityId,
      defaultTravellers: defaultTravellers ?? this.defaultTravellers,
      defaultBudgetIsTotal: defaultBudgetIsTotal ?? this.defaultBudgetIsTotal,
      styles: styles ?? this.styles,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'homeCityId': homeCityId,
    'defaultTravellers': defaultTravellers,
    'defaultBudgetIsTotal': defaultBudgetIsTotal,
    'styles': styles,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
    homeCityId: j['homeCityId'] as String? ?? 'mumbai',
    defaultTravellers: j['defaultTravellers'] as int? ?? 2,
    defaultBudgetIsTotal: j['defaultBudgetIsTotal'] as bool? ?? true,
    styles: ((j['styles'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList(),
  );
}
