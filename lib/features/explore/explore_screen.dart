import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/trip_card.dart';
import '../../data/places_data.dart';
import '../../data/providers_data.dart';
import '../../models/trip.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../trips/trip_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  SortMode _sort = SortMode.bestMatch;
  TripCategory? _category;
  String? _providerId;
  bool _includeOver = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = state.queryOrDefault;
    final hasSearched = state.query != null;
    final hasBudget = query.budgetAmount != null;

    final results = TripSearchService.search(
      query,
      includeOver: _includeOver || !hasBudget,
      sort: _sort,
      category: _category,
      providerId: _providerId,
    );
    final within = results.where((r) => r.match == BudgetMatch.within).length;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Explore trips',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
                PopupMenuButton<SortMode>(
                  tooltip: 'Sort',
                  icon: const Icon(Icons.sort, color: AppColors.primary),
                  initialValue: _sort,
                  onSelected: (v) => setState(() => _sort = v),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: SortMode.bestMatch,
                      child: Text('Best match'),
                    ),
                    PopupMenuItem(
                      value: SortMode.priceLow,
                      child: Text('Price: low to high'),
                    ),
                    PopupMenuItem(
                      value: SortMode.distance,
                      child: Text('Nearest first'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: _querySummary(state, hasSearched),
          ),
          const SizedBox(height: 10),
          _categoryChips(),
          const SizedBox(height: 4),
          _providerChips(),
          if (hasBudget)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${results.length} ${results.length == 1 ? 'trip' : 'trips'} · $within within budget',
                      style: const TextStyle(
                        color: AppColors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Text(
                    'Show over budget',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  Switch(
                    value: _includeOver,
                    activeThumbColor: AppColors.primary,
                    onChanged: (v) => setState(() => _includeOver = v),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                '${results.length} trips · set a budget on Home to see budget match',
                style: const TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            ),
          const SizedBox(height: 6),
          Expanded(
            child: results.isEmpty
                ? _noResults(state, query.travellers)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: results.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final r = results[i];
                      return TripCard(
                        result: r,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TripDetailsScreen(
                              tripId: r.trip.id,
                              query: query,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _querySummary(AppState state, bool hasSearched) {
    final q = state.queryOrDefault;
    final origin = placeById(q.originId)?.name ?? q.originId;
    final dest = q.destinationId == null
        ? 'Anywhere nearby'
        : (placeById(q.destinationId!)?.name ?? q.destinationId!);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasSearched
                      ? '$origin → $dest'
                      : 'Showing all trips from $origin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasSearched
                      ? '${TripSearchService.budgetSummary(q)} · ${q.travellers} ${q.travellers == 1 ? 'traveller' : 'travellers'} · '
                            '${q.destinationId == null ? 'up to ${q.maxDistanceKm} km' : 'fixed destination'}'
                            '${q.travelDate == null ? '' : ' · ${formatDate(q.travelDate!)}'}'
                      : 'Enter your budget on Home to rank trips for you.',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => state.goToTab(0),
            style: TextButton.styleFrom(foregroundColor: AppColors.orange),
            child: Text(hasSearched ? 'Edit' : 'Set budget'),
          ),
        ],
      ),
    );
  }

  Widget _categoryChips() {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _chip(
            'All',
            _category == null,
            () => setState(() => _category = null),
          ),
          for (final c in TripCategory.values)
            _chip(c.label, _category == c, () => setState(() => _category = c)),
        ],
      ),
    );
  }

  Widget _providerChips() {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _chip(
            'All operators',
            _providerId == null,
            () => setState(() => _providerId = null),
            icon: Icons.business_outlined,
          ),
          for (final p in kProviders)
            _chip(
              p.name,
              _providerId == p.id,
              () => setState(() => _providerId = p.id),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    String label,
    bool selected,
    VoidCallback onTap, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: icon == null
            ? null
            : Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : AppColors.primary,
              ),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.charcoal,
          fontSize: 13,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _noResults(AppState state, int travellers) {
    final cheapest = TripSearchService.cheapest(state.queryOrDefault);
    final hint = cheapest == null
        ? 'Try a bigger budget or distance.'
        : 'The cheapest trip from your city is ${cheapest.trip.title} at '
              '${formatInr(cheapest.total)} for $travellers. Try raising your '
              'budget or distance, or switch on "Show over budget".';
    return EmptyState(
      icon: Icons.search_off,
      title: 'No trips fit this search',
      message: hint,
      actionLabel: 'Change my search',
      onAction: () => state.goToTab(0),
    );
  }
}
