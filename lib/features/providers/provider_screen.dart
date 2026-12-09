import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/trip_card.dart';
import '../../data/providers_data.dart';
import '../../models/travel_provider.dart';
import '../../data/trips_data.dart';
import '../../services/contact_service.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../trips/trip_details_screen.dart';

/// One operator: who they are, link to the official site, and their trips.
class ProviderScreen extends StatelessWidget {
  final String providerId;
  const ProviderScreen({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    final provider = providerById(providerId);
    if (provider == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.business_outlined,
          title: 'Operator not found',
          message: 'This operator is no longer listed.',
        ),
      );
    }
    final state = context.watch<AppState>();
    final query = state.queryOrDefault;
    final results = <TripResult>[];
    for (final t in kTrips.where((t) => t.providerId == providerId)) {
      final r = TripSearchService.evaluate(t, query);
      if (r != null) results.add(r);
    }
    TripSearchService.sortResults(results, SortMode.priceLow);

    return Scaffold(
      appBar: AppBar(title: Text(provider.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Text(
                        provider.initials,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            provider.type.label,
                            style: const TextStyle(color: AppColors.orange),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  provider.about,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in provider.specialities)
                      InfoChip(label: s, color: Colors.white),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Visit official website',
            icon: Icons.open_in_new,
            onPressed: () => openWebsite(provider.website),
          ),
          const SizedBox(height: 8),
          Text(
            provider.website,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Text(
            results.isEmpty
                ? 'No trips yet'
                : 'Trips in BudgetGo (${results.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (final r in results) ...[
            TripCard(
              result: r,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TripDetailsScreen(tripId: r.trip.id, query: query),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
