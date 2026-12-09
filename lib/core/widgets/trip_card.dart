import 'package:flutter/material.dart';

import '../../models/trip.dart';
import '../../services/trip_search_service.dart';
import '../constants/app_colors.dart';
import '../utils/format.dart';
import '../utils/ui_helpers.dart';
import 'budget_badge.dart';
import 'info_chip.dart';

/// List card for one trip result: operator, destination, price and budget fit.
class TripCard extends StatelessWidget {
  final TripResult result;
  final VoidCallback onTap;
  final bool compact;

  const TripCard({
    super.key,
    required this.result,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final trip = result.trip;
    final color = tripCategoryColor(trip.category);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    tripCategoryIcon(trip.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'by ${result.provider.name}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${result.destination.name} · ${result.distanceKm} km · ${trip.durationLabel}',
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatInr(result.total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '${formatInr(result.perPersonTotal)} per person · '
                        '${result.travellers} ${result.travellers == 1 ? 'traveller' : 'travellers'}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (result.match != BudgetMatch.unknown)
                  BudgetBadge(match: result.match),
              ],
            ),
            if (!compact) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  InfoChip(
                    label: trip.priceKind.label,
                    color: trip.priceKind.name == 'estimate'
                        ? AppColors.orange
                        : AppColors.success,
                    icon: Icons.sell_outlined,
                  ),
                  InfoChip(label: trip.category.label, color: color),
                  if (result.remaining != null &&
                      result.match != BudgetMatch.unknown)
                    InfoChip(
                      label: result.remaining! >= 0
                          ? '${formatInr(result.remaining!)} left'
                          : '${formatInr(-result.remaining!)} over',
                      color: result.remaining! >= 0
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
