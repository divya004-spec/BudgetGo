enum BookingSource { inApp, external }

enum BookingStatus { requested, confirmed, completed, cancelled }

/// estimated / listed come from BudgetGo data; quoted / confirmed come from
/// the provider and are entered by the traveller.
enum PriceStatus { estimated, listed, quoted, confirmed }

extension BookingStatusLabel on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.requested:
        return 'Requested';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.cancelled:
        return 'Cancelled';
    }
  }
}

extension PriceStatusLabel on PriceStatus {
  String get label {
    switch (this) {
      case PriceStatus.estimated:
        return 'Estimated price';
      case PriceStatus.listed:
        return 'Listed price';
      case PriceStatus.quoted:
        return 'Provider quote';
      case PriceStatus.confirmed:
        return 'Confirmed price';
    }
  }

  /// Only quoted / confirmed prices come from the provider itself.
  bool get isFromProvider =>
      this == PriceStatus.quoted || this == PriceStatus.confirmed;
}

class Booking {
  final String id;
  final BookingSource source;
  final BookingStatus status;
  final PriceStatus priceStatus;
  final String title;
  final String providerName;
  final String? providerWebsite;
  final String destinationName;
  final int travellers;
  final DateTime travelDate;
  final double totalAmount;

  /// Planned amount per category (empty for external bookings where the
  /// split is unknown).
  final Map<String, double> plannedBreakdown;
  final String leadName;
  final String leadPhone;
  final String notes;
  final bool paid;
  final String? tripId;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.source,
    required this.status,
    required this.priceStatus,
    required this.title,
    required this.providerName,
    this.providerWebsite,
    required this.destinationName,
    required this.travellers,
    required this.travelDate,
    required this.totalAmount,
    this.plannedBreakdown = const {},
    this.leadName = '',
    this.leadPhone = '',
    this.notes = '',
    this.paid = false,
    this.tripId,
    required this.createdAt,
  });

  double get perPerson =>
      travellers <= 0 ? totalAmount : totalAmount / travellers;

  bool get isActive =>
      status == BookingStatus.requested || status == BookingStatus.confirmed;

  Booking copyWith({
    BookingStatus? status,
    PriceStatus? priceStatus,
    double? totalAmount,
    bool? paid,
    String? notes,
  }) {
    return Booking(
      id: id,
      source: source,
      status: status ?? this.status,
      priceStatus: priceStatus ?? this.priceStatus,
      title: title,
      providerName: providerName,
      providerWebsite: providerWebsite,
      destinationName: destinationName,
      travellers: travellers,
      travelDate: travelDate,
      totalAmount: totalAmount ?? this.totalAmount,
      plannedBreakdown: plannedBreakdown,
      leadName: leadName,
      leadPhone: leadPhone,
      notes: notes ?? this.notes,
      paid: paid ?? this.paid,
      tripId: tripId,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'source': source.name,
    'status': status.name,
    'priceStatus': priceStatus.name,
    'title': title,
    'providerName': providerName,
    'providerWebsite': providerWebsite,
    'destinationName': destinationName,
    'travellers': travellers,
    'travelDate': travelDate.toIso8601String(),
    'totalAmount': totalAmount,
    'plannedBreakdown': plannedBreakdown,
    'leadName': leadName,
    'leadPhone': leadPhone,
    'notes': notes,
    'paid': paid,
    'tripId': tripId,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Booking.fromJson(Map<String, dynamic> j) {
    final planned = <String, double>{};
    final raw = j['plannedBreakdown'];
    if (raw is Map) {
      raw.forEach((k, v) => planned[k.toString()] = (v as num).toDouble());
    }
    return Booking(
      id: j['id'] as String,
      source: BookingSource.values.byName(j['source'] as String),
      status: BookingStatus.values.byName(j['status'] as String),
      priceStatus: PriceStatus.values.byName(j['priceStatus'] as String),
      title: j['title'] as String,
      providerName: j['providerName'] as String,
      providerWebsite: j['providerWebsite'] as String?,
      destinationName: j['destinationName'] as String,
      travellers: j['travellers'] as int,
      travelDate: DateTime.parse(j['travelDate'] as String),
      totalAmount: (j['totalAmount'] as num).toDouble(),
      plannedBreakdown: planned,
      leadName: j['leadName'] as String? ?? '',
      leadPhone: j['leadPhone'] as String? ?? '',
      notes: j['notes'] as String? ?? '',
      paid: j['paid'] as bool? ?? false,
      tripId: j['tripId'] as String?,
      createdAt: DateTime.parse(j['createdAt'] as String),
    );
  }
}
