enum ProviderType { nationalOperator, smallOperator, government }

extension ProviderTypeLabel on ProviderType {
  String get label {
    switch (this) {
      case ProviderType.nationalOperator:
        return 'National tour operator';
      case ProviderType.smallOperator:
        return 'Small / local operator';
      case ProviderType.government:
        return 'Government tourism';
    }
  }
}

/// A real-world travel company or tourism body.
class TravelProvider {
  final String id;
  final String name;
  final ProviderType type;
  final String tagline;
  final String about;

  /// Official website (https). We link to it for enquiries and live prices.
  final String website;
  final List<String> specialities;

  const TravelProvider({
    required this.id,
    required this.name,
    required this.type,
    required this.tagline,
    required this.about,
    required this.website,
    this.specialities = const [],
  });

  /// Two-letter initials used as a logo placeholder.
  String get initials {
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words[0].substring(0, 1) + words[1].substring(0, 1)).toUpperCase();
  }
}
