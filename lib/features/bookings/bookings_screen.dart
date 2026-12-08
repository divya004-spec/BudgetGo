import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'My Bookings',
      subtitle: 'Manage your in-app and external travel bookings.',
      icon: Icons.luggage,
    );
  }
}
