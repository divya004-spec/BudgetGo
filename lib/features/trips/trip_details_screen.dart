import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/budget_badge.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../data/places_data.dart';
import '../../data/providers_data.dart';
import '../../data/trips_data.dart';
import '../../models/search_query.dart';
import '../../models/travel_provider.dart';
import '../../models/trip.dart';
import '../../services/contact_service.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../providers/provider_screen.dart';
import 'booking_form_screen.dart';
import 'contact_sheet.dart';

class TripDetailsScreen extends StatelessWidget {
  final String tripId;

  /// The search the trip is priced against. Defaults to the current search.
  final SearchQuery? query;

  const TripDetailsScreen({super.key, required this.tripId, this.query});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final trip = tripById(tripId);
    final q = query ?? state.queryOrDefault;
    final result = trip == null ? null : TripSearchService.evaluate(trip, q);

    if (trip == null || result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip details')),
        body: const Center(child: Text('This trip is no longer available.')),
      );
    }

    final saved = state.isSaved(trip.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip details'),
        actions: [
          IconButton(
            tooltip: saved ? 'Remove from saved' : 'Save trip',
            icon: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              color: saved ? AppColors.danger : AppColors.charcoal,
            ),
            onPressed: () {
              state.toggleSaved(trip.id);
              showSnack(
                context,
                saved ? 'Removed from saved trips' : 'Saved to your profile',
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _hero(result),
          const SizedBox(height: 16),
          _priceCard(result),
          const SizedBox(height: 16),
          _breakdown(result),
          const SizedBox(height: 22),
          const SectionTitle(title: 'About this trip'),
          const SizedBox(height: 8),
          Text(trip.summary, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in trip.highlights)
                InfoChip(label: h, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 10),
          _factRow(
            Icons.calendar_today_outlined,
            'Best season',
            trip.bestSeason,
          ),
          _factRow(
            Icons.route_outlined,
            'Distance from ${placeById(q.originId)?.name ?? 'you'}',
            '${result.distanceKm} km (approx. by road)',
          ),
          _factRow(Icons.schedule, 'Duration', trip.durationLabel),
          const SizedBox(height: 18),
          _listCard(
            'Inclusions',
            trip.inclusions,
            Icons.check_circle_outline,
            AppColors.success,
          ),
          const SizedBox(height: 12),
          _listCard(
            'Exclusions',
            trip.exclusions,
            Icons.cancel_outlined,
            AppColors.danger,
          ),
          const SizedBox(height: 22),
          _providerCard(context, result),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Contact',
                  icon: Icons.support_agent,
                  outlined: true,
                  onPressed: () => showContactSheet(
                    context,
                    result: result,
                    query: q,
                    travellerName: state.displayName,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Book in app',
                  icon: Icons.luggage_outlined,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BookingFormScreen(tripId: trip.id, query: q),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(TripResult r) {
    final color = tripCategoryColor(r.trip.category);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            tripCategoryIcon(r.trip.category),
            color: Colors.white70,
            size: 34,
          ),
          const SizedBox(height: 14),
          Text(
            r.trip.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${r.destination.name}, ${r.destination.region} · ${r.trip.durationLabel}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 4),
          Text(
            'by ${r.provider.name}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard(TripResult r) {
    final isEstimate = r.trip.priceKind == PriceKind.estimate;
    final noteColor = isEstimate ? AppColors.orange : AppColors.success;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total trip cost',
                  style: TextStyle(color: AppColors.grey),
                ),
              ),
              if (r.match != BudgetMatch.unknown) BudgetBadge(match: r.match),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            formatInr(r.total),
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${formatInr(r.perPersonTotal)} per person · ${r.travellers} ${r.travellers == 1 ? 'traveller' : 'travellers'}',
            style: const TextStyle(color: AppColors.charcoal),
          ),
          if (r.remaining != null) ...[
            const Divider(height: 26),
            _kv('Your budget', formatInr(r.total + r.remaining!)),
            const SizedBox(height: 6),
            _kv(
              r.remaining! >= 0 ? 'Remaining budget' : 'Over budget by',
              formatInr(r.remaining!.abs()),
              valueColor: r.remaining! >= 0
                  ? AppColors.success
                  : AppColors.danger,
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: noteColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: noteColor),
                    const SizedBox(width: 6),
                    Text(
                      r.trip.priceKind.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: noteColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Not a confirmed booking price. Availability and the final '
                  'amount must be confirmed by the operator.',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                Text(
                  r.trip.sourceNote,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                if (r.originAdjusted) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Transport is re-estimated for your starting city.',
                    style: TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(k, style: const TextStyle(color: AppColors.grey)),
        ),
        Text(
          v,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: valueColor ?? AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  Widget _breakdown(TripResult r) {
    final group = r.groupBreakdown;
    final per = r.perPerson.toMap();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cost breakdown',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Row(
            children: const [
              Expanded(child: SizedBox()),
              SizedBox(
                width: 84,
                child: Text(
                  'Per person',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ),
              SizedBox(
                width: 88,
                child: Text(
                  'Group',
                  textAlign: TextAlign.right,
                  style: TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
          const Divider(height: 14),
          for (final e in group.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(
                    expenseCategoryIcon(e.key),
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.key)),
                  SizedBox(
                    width: 84,
                    child: Text(
                      formatInr(per[e.key] ?? 0),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: AppColors.grey),
                    ),
                  ),
                  SizedBox(
                    width: 88,
                    child: Text(
                      formatInr(e.value),
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              SizedBox(
                width: 84,
                child: Text(
                  formatInr(r.perPersonTotal),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              SizedBox(
                width: 88,
                child: Text(
                  formatInr(r.total),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _factRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.grey)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listCard(
    String title,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _providerCard(BuildContext context, TripResult r) {
    final p = r.provider;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Text(
                  p.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      p.type.label,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(p.about, style: const TextStyle(fontSize: 13, height: 1.4)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Official website'),
                onPressed: () => openWebsite(p.website),
              ),
              ActionChip(
                avatar: const Icon(Icons.apps, size: 16),
                label: const Text('All trips'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProviderScreen(providerId: p.id),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Compare prices on',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final site in kComparisonSites.entries)
                ActionChip(
                  label: Text(site.key),
                  onPressed: () => openWebsite(site.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
