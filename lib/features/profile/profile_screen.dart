import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'My Profile',
      subtitle: 'Manage your account and travel preferences.',
      icon: Icons.person,
    );
  }
}
