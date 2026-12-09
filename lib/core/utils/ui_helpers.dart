import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/trip.dart';
import '../../services/trip_search_service.dart';
import '../constants/app_colors.dart';

IconData expenseCategoryIcon(String category) {
  switch (category) {
    case 'Transport':
      return Icons.directions_bus_outlined;
    case 'Stay':
      return Icons.hotel_outlined;
    case 'Food':
      return Icons.restaurant_outlined;
    case 'Activities':
      return Icons.hiking_outlined;
    case 'Shopping':
      return Icons.shopping_bag_outlined;
    default:
      return Icons.more_horiz;
  }
}

IconData tripCategoryIcon(TripCategory c) {
  switch (c) {
    case TripCategory.groupTour:
      return Icons.groups_outlined;
    case TripCategory.trekCamping:
      return Icons.terrain;
    case TripCategory.stayGetaway:
      return Icons.cabin_outlined;
    case TripCategory.pilgrimage:
      return Icons.temple_hindu_outlined;
    case TripCategory.wildlife:
      return Icons.pets_outlined;
  }
}

Color tripCategoryColor(TripCategory c) {
  switch (c) {
    case TripCategory.groupTour:
      return const Color(0xFF2F6F5E);
    case TripCategory.trekCamping:
      return const Color(0xFF5B7F3A);
    case TripCategory.stayGetaway:
      return const Color(0xFF3C6E8F);
    case TripCategory.pilgrimage:
      return const Color(0xFFB0703A);
    case TripCategory.wildlife:
      return const Color(0xFF8A5A2B);
  }
}

class MatchStyle {
  final String label;
  final Color color;
  final IconData icon;
  const MatchStyle(this.label, this.color, this.icon);
}

MatchStyle matchStyle(BudgetMatch m) {
  switch (m) {
    case BudgetMatch.within:
      return const MatchStyle(
        'Within budget',
        AppColors.success,
        Icons.check_circle_outline,
      );
    case BudgetMatch.slightlyOver:
      return const MatchStyle(
        'Slightly over',
        AppColors.warning,
        Icons.warning_amber_rounded,
      );
    case BudgetMatch.over:
      return const MatchStyle(
        'Over budget',
        AppColors.danger,
        Icons.error_outline,
      );
    case BudgetMatch.unknown:
      return const MatchStyle(
        'Set a budget',
        AppColors.grey,
        Icons.info_outline,
      );
  }
}

Color bookingStatusColor(BookingStatus s) {
  switch (s) {
    case BookingStatus.requested:
      return AppColors.warning;
    case BookingStatus.confirmed:
      return AppColors.success;
    case BookingStatus.completed:
      return AppColors.primary;
    case BookingStatus.cancelled:
      return AppColors.danger;
  }
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
