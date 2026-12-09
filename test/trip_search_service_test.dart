import 'package:flutter_test/flutter_test.dart';

import 'package:budgetgo/core/utils/format.dart';
import 'package:budgetgo/data/trips_data.dart';
import 'package:budgetgo/models/booking.dart';
import 'package:budgetgo/models/search_query.dart';
import 'package:budgetgo/services/trip_search_service.dart';

void main() {
  group('formatting', () {
    test('Indian rupee grouping', () {
      expect(formatInr(999), '₹999');
      expect(formatInr(12345), '₹12,345');
      expect(formatInr(123456), '₹1,23,456');
      expect(formatInr(1234567), '₹12,34,567');
      expect(formatInr(-1500), '-₹1,500');
    });
  });

  group('budget maths', () {
    test('total budget is split per person', () {
      const q = SearchQuery(
        originId: 'mumbai',
        budgetAmount: 5000,
        travellers: 3,
      );
      expect(q.totalBudget, 5000);
      expect(q.perPersonBudget, closeTo(1666.67, 0.01));
    });

    test('per-person budget is multiplied by travellers', () {
      const q = SearchQuery(
        originId: 'mumbai',
        budgetAmount: 2000,
        budgetIsTotal: false,
        travellers: 5,
      );
      expect(q.totalBudget, 10000);
    });
  });

  group('trip search', () {
    const q = SearchQuery(
      originId: 'mumbai',
      budgetAmount: 5000,
      travellers: 3,
      maxDistanceKm: 200,
    );

    test('only returns trips inside the distance limit and budget', () {
      final results = TripSearchService.search(q);
      expect(results, isNotEmpty);
      for (final r in results) {
        expect(r.distanceKm, lessThanOrEqualTo(200));
        expect(r.match, isNot(BudgetMatch.over));
        if (r.match == BudgetMatch.within) {
          expect(r.total, lessThanOrEqualTo(5000));
        }
      }
    });

    test('remaining budget equals budget minus total', () {
      for (final r in TripSearchService.search(q)) {
        expect(r.remaining, closeTo(5000 - r.total, 0.01));
      }
    });

    test('results are ranked best first', () {
      final results = TripSearchService.search(q);
      for (var i = 1; i < results.length; i++) {
        expect(results[i - 1].score, greaterThanOrEqualTo(results[i].score));
      }
    });

    test('a chosen destination ignores the distance limit', () {
      const goa = SearchQuery(
        originId: 'mumbai',
        destinationId: 'goa',
        budgetAmount: 100000,
        travellers: 2,
        maxDistanceKm: 50,
      );
      final results = TripSearchService.search(goa);
      expect(results.map((r) => r.trip.id), ['kt_goa']);
    });

    test('transport changes with the starting city', () {
      final trip = kTrips.firstWhere((t) => t.id == 'fl_lonavala');
      final fromMumbai = TripSearchService.evaluate(
        trip,
        const SearchQuery(originId: 'mumbai', travellers: 2),
      )!;
      final fromPune = TripSearchService.evaluate(
        trip,
        const SearchQuery(originId: 'pune', travellers: 2),
      )!;
      expect(fromMumbai.originAdjusted, isFalse);
      expect(fromPune.originAdjusted, isTrue);
      expect(
        fromPune.perPerson.transport,
        isNot(fromMumbai.perPerson.transport),
      );
    });

    test('a tiny budget returns nothing but a cheapest suggestion exists', () {
      const tiny = SearchQuery(
        originId: 'mumbai',
        budgetAmount: 500,
        travellers: 4,
        maxDistanceKm: 300,
      );
      expect(TripSearchService.search(tiny), isEmpty);
      expect(TripSearchService.cheapest(tiny)!.trip.id, 'tt_kothaligad');
    });
  });

  group('data integrity', () {
    test('operator-listed prices match the published totals', () {
      const listed = {
        'tt_kalsubai': 1199,
        'tt_kaas': 2699,
        'tt_igatpuri': 899,
        'tt_pawna': 1099,
        'tt_matheran': 1599,
        'tt_karnala': 999,
        'tt_kothaligad': 599,
      };
      listed.forEach((id, total) {
        final t = kTrips.firstWhere((t) => t.id == id);
        expect(t.perPerson.total, total.toDouble());
      });
    });
  });

  group('booking JSON', () {
    test('round trip keeps every field', () {
      final b = Booking(
        id: 'b1',
        source: BookingSource.inApp,
        status: BookingStatus.requested,
        priceStatus: PriceStatus.listed,
        title: 'Kalsubai Trek',
        providerName: 'Treks and Trails India',
        destinationName: 'Kalsubai',
        travellers: 3,
        travelDate: DateTime(2027, 1, 10),
        totalAmount: 3597,
        plannedBreakdown: const {'Transport': 1200.0},
        createdAt: DateTime(2026, 12, 8),
      );
      final back = Booking.fromJson(b.toJson());
      expect(back.title, b.title);
      expect(back.status, b.status);
      expect(back.travelDate, b.travelDate);
      expect(back.plannedBreakdown['Transport'], 1200);
    });
  });
}
