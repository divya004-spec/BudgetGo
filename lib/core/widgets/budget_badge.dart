import 'package:flutter/material.dart';

import '../../services/trip_search_service.dart';
import '../utils/ui_helpers.dart';
import 'info_chip.dart';

class BudgetBadge extends StatelessWidget {
  final BudgetMatch match;
  const BudgetBadge({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final s = matchStyle(match);
    return InfoChip(label: s.label, color: s.color, icon: s.icon);
  }
}
