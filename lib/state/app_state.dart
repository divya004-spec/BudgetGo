import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/format.dart';
import '../data/places_data.dart';
import '../data/trips_data.dart';
import '../models/booking.dart';
import '../models/expense_entry.dart';
import '../models/search_query.dart';
import '../models/user_profile.dart';
import '../services/trip_search_service.dart';

/// Single source of truth for the app. Everything the traveller creates
/// (profile, saved trips, bookings, expenses) is stored on the device with
/// SharedPreferences, so it survives app restarts.
class AppState extends ChangeNotifier {
  AppState._(this._prefs);

  final SharedPreferences _prefs;
  static const String _storageKey = 'budgetgo_state_v1';

  UserProfile _profile = const UserProfile();
  final List<SavedTraveller> _travellers = [];
  final Set<String> _savedTripIds = {};
  final List<Booking> _bookings = [];
  final List<ExpenseEntry> _expenses = [];
  SearchQuery? _query;
  int _tabIndex = 0;
  String? _selectedBookingId;
  int _idCounter = 0;

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final state = AppState._(prefs);
    state._read();
    return state;
  }

  // ---------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------
  UserProfile get profile => _profile;
  List<SavedTraveller> get travellers => List.unmodifiable(_travellers);
  Set<String> get savedTripIds => Set.unmodifiable(_savedTripIds);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<ExpenseEntry> get expenses => List.unmodifiable(_expenses);
  SearchQuery? get query => _query;
  int get tabIndex => _tabIndex;

  /// The current search, or sensible defaults (no budget) when the traveller
  /// has not searched yet. Used wherever a query is needed to price a trip.
  SearchQuery get queryOrDefault =>
      _query ??
      SearchQuery(
        originId: _profile.homeCityId,
        travellers: _profile.defaultTravellers,
        budgetIsTotal: _profile.defaultBudgetIsTotal,
        maxDistanceKm: 1000,
      );

  String get displayName =>
      _profile.name.trim().isEmpty ? 'Traveller' : _profile.name.trim();

  // ---------------------------------------------------------------------
  // Navigation + search
  // ---------------------------------------------------------------------
  void goToTab(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void setQuery(SearchQuery? q) {
    _query = q;
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Profile + saved travellers
  // ---------------------------------------------------------------------
  void updateProfile(UserProfile p) {
    _profile = p;
    _save();
    notifyListeners();
  }

  void addTraveller(String name, String relation, String phone) {
    _travellers.add(
      SavedTraveller(
        id: _newId(),
        name: name.trim(),
        relation: relation.trim(),
        phone: phone.trim(),
      ),
    );
    _save();
    notifyListeners();
  }

  void removeTraveller(String id) {
    _travellers.removeWhere((t) => t.id == id);
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Saved trips
  // ---------------------------------------------------------------------
  bool isSaved(String tripId) => _savedTripIds.contains(tripId);

  void toggleSaved(String tripId) {
    if (!_savedTripIds.remove(tripId)) _savedTripIds.add(tripId);
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Bookings
  // ---------------------------------------------------------------------
  String newBookingId() => _newId();

  Booking? bookingById(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  void addBooking(Booking b) {
    _bookings.insert(0, b);
    _selectedBookingId ??= b.id;
    _save();
    notifyListeners();
  }

  void updateBooking(Booking b) {
    final i = _bookings.indexWhere((x) => x.id == b.id);
    if (i == -1) return;
    _bookings[i] = b;
    _save();
    notifyListeners();
  }

  void deleteBooking(String id) {
    _bookings.removeWhere((b) => b.id == id);
    _expenses.removeWhere((e) => e.bookingId == id);
    if (_selectedBookingId == id) _selectedBookingId = null;
    _save();
    notifyListeners();
  }

  List<Booking> get upcomingBookings {
    final today = dateOnly(DateTime.now());
    final list = _bookings
        .where((b) => b.isActive && !dateOnly(b.travelDate).isBefore(today))
        .toList();
    list.sort((a, b) => a.travelDate.compareTo(b.travelDate));
    return list;
  }

  /// Completed trips, plus active bookings whose travel date has passed.
  List<Booking> get completedBookings {
    final today = dateOnly(DateTime.now());
    final list = _bookings
        .where(
          (b) =>
              b.status == BookingStatus.completed ||
              (b.isActive && dateOnly(b.travelDate).isBefore(today)),
        )
        .toList();
    list.sort((a, b) => b.travelDate.compareTo(a.travelDate));
    return list;
  }

  List<Booking> get cancelledBookings {
    final list = _bookings
        .where((b) => b.status == BookingStatus.cancelled)
        .toList();
    list.sort((a, b) => b.travelDate.compareTo(a.travelDate));
    return list;
  }

  // ---------------------------------------------------------------------
  // Expenses
  // ---------------------------------------------------------------------
  void selectBooking(String? id) {
    _selectedBookingId = id;
    notifyListeners();
  }

  /// Booking shown on the Expenses tab (falls back to the first usable one).
  Booking? get selectedBooking {
    if (_selectedBookingId != null) {
      final b = bookingById(_selectedBookingId!);
      if (b != null) return b;
    }
    for (final b in _bookings) {
      if (b.status != BookingStatus.cancelled) return b;
    }
    return null;
  }

  List<ExpenseEntry> expensesFor(String bookingId) {
    final list = _expenses.where((e) => e.bookingId == bookingId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double spentFor(String bookingId) =>
      expensesFor(bookingId).fold(0.0, (sum, e) => sum + e.amount);

  Map<String, double> spentByCategory(String bookingId) {
    final map = <String, double>{};
    for (final e in expensesFor(bookingId)) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  void addExpense({
    required String bookingId,
    required String category,
    required double amount,
    String note = '',
    String paidBy = '',
    DateTime? date,
  }) {
    _expenses.add(
      ExpenseEntry(
        id: _newId(),
        bookingId: bookingId,
        category: category,
        amount: amount,
        note: note.trim(),
        paidBy: paidBy.trim(),
        date: date ?? DateTime.now(),
      ),
    );
    _save();
    notifyListeners();
  }

  void deleteExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Demo data + reset
  // ---------------------------------------------------------------------

  /// Adds two example bookings with expenses, so every screen can be
  /// demonstrated without typing data first.
  void loadDemoData() {
    final now = DateTime.now();
    final trip = tripById('tt_kalsubai');
    if (trip != null) {
      final q = SearchQuery(
        originId: _profile.homeCityId,
        travellers: 4,
        budgetAmount: 8000,
        maxDistanceKm: 300,
      );
      final r = TripSearchService.evaluate(trip, q);
      if (r != null) {
        final id = _newId();
        addBooking(
          Booking(
            id: id,
            source: BookingSource.inApp,
            status: BookingStatus.confirmed,
            priceStatus: PriceStatus.listed,
            title: trip.title,
            providerName: r.provider.name,
            providerWebsite: r.provider.website,
            destinationName: r.destination.name,
            travellers: 4,
            travelDate: now.add(const Duration(days: 12)),
            totalAmount: r.total,
            plannedBreakdown: r.groupBreakdown,
            leadName: displayName,
            createdAt: now,
            tripId: trip.id,
          ),
        );
        addExpense(
          bookingId: id,
          category: 'Transport',
          amount: 1500,
          note: 'Bus tickets (advance)',
          paidBy: displayName,
        );
        addExpense(
          bookingId: id,
          category: 'Food',
          amount: 450,
          note: 'Snacks for the trek',
          paidBy: displayName,
        );
      }
    }
    final goaId = _newId();
    addBooking(
      Booking(
        id: goaId,
        source: BookingSource.external,
        status: BookingStatus.completed,
        priceStatus: PriceStatus.confirmed,
        title: 'Goa group tour',
        providerName: 'Kesari Tours',
        providerWebsite: 'https://www.kesari.in',
        destinationName: 'Goa',
        travellers: 3,
        travelDate: now.subtract(const Duration(days: 30)),
        totalAmount: 36000,
        leadName: displayName,
        paid: true,
        notes: 'Sample booking added by Load sample data.',
        createdAt: now.subtract(const Duration(days: 45)),
      ),
    );
    addExpense(
      bookingId: goaId,
      category: 'Shopping',
      amount: 2200,
      note: 'Souvenirs',
      paidBy: displayName,
    );
    addExpense(
      bookingId: goaId,
      category: 'Food',
      amount: 3100,
      note: 'Meals outside the package',
      paidBy: displayName,
    );
    notifyListeners();
  }

  void clearAll() {
    _profile = const UserProfile();
    _travellers.clear();
    _savedTripIds.clear();
    _bookings.clear();
    _expenses.clear();
    _query = null;
    _selectedBookingId = null;
    _tabIndex = 0;
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Persistence
  // ---------------------------------------------------------------------
  String _newId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  void _save() {
    try {
      final data = <String, dynamic>{
        'profile': _profile.toJson(),
        'travellers': _travellers.map((t) => t.toJson()).toList(),
        'savedTripIds': _savedTripIds.toList(),
        'bookings': _bookings.map((b) => b.toJson()).toList(),
        'expenses': _expenses.map((e) => e.toJson()).toList(),
        'query': _query?.toJson(),
      };
      _prefs.setString(_storageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('BudgetGo: could not save data: $e');
    }
  }

  void _read() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final profile = data['profile'];
      if (profile is Map<String, dynamic>) {
        _profile = UserProfile.fromJson(profile);
      }
      for (final t in (data['travellers'] as List? ?? const [])) {
        _travellers.add(SavedTraveller.fromJson(t as Map<String, dynamic>));
      }
      for (final id in (data['savedTripIds'] as List? ?? const [])) {
        _savedTripIds.add(id.toString());
      }
      for (final b in (data['bookings'] as List? ?? const [])) {
        _bookings.add(Booking.fromJson(b as Map<String, dynamic>));
      }
      for (final e in (data['expenses'] as List? ?? const [])) {
        _expenses.add(ExpenseEntry.fromJson(e as Map<String, dynamic>));
      }
      final q = data['query'];
      if (q is Map<String, dynamic> &&
          placeById(q['originId'] as String) != null) {
        _query = SearchQuery.fromJson(q);
      }
    } catch (e) {
      // Corrupt data should never crash the app: start fresh instead.
      debugPrint('BudgetGo: ignoring unreadable saved data: $e');
      _bookings.clear();
      _expenses.clear();
      _travellers.clear();
      _savedTripIds.clear();
      _query = null;
    }
  }
}
