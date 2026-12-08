import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _budgetController = TextEditingController();
  final _locationController = TextEditingController();
  final _destinationController = TextEditingController();
  final _travellersController = TextEditingController();
  final _distanceController = TextEditingController();

  bool _isTotalBudget = true;

  @override
  void dispose() {
    _budgetController.dispose();
    _locationController.dispose();
    _destinationController.dispose();
    _travellersController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  void _onFindTrip() {
    FocusScope.of(context).unfocus();

    final budget = double.tryParse(_budgetController.text.trim());
    final travellers = int.tryParse(_travellersController.text.trim());

    String message;
    if (budget == null || budget <= 0) {
      message = 'Please enter a valid budget.';
    } else if (travellers == null || travellers <= 0) {
      message = 'Please enter the number of travellers.';
    } else {
      final total = _isTotalBudget ? budget : budget * travellers;
      final perPerson = total / travellers;
      message = 'Total ₹${total.toStringAsFixed(0)}  •  '
          '₹${perPerson.toStringAsFixed(0)} per person. '
          'Trip search arrives in Phase 2.';
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildBanner(),
            const SizedBox(height: 28),
            const Text(
              'Plan your trip',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tell us your budget and travel preferences.',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
            _buildForm(),
            const SizedBox(height: 28),
            const Text(
              'Explore popular destinations',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Discover places worth visiting. Your budget decides how far you go!',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, Traveller!',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Where are we going today?',
              style: TextStyle(color: AppColors.grey),
            ),
          ],
        ),
        CircleAvatar(
          backgroundColor: AppColors.mint,
          child: Icon(Icons.person, color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your budget.\nYour next adventure.',
            style: TextStyle(
              fontSize: 25,
              height: 1.3,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Find amazing places that fit your pocket.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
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
          const Text(
            'How much do you want to spend?',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _budgetToggle(
                  title: 'Total Budget',
                  selected: _isTotalBudget,
                  onTap: () => setState(() => _isTotalBudget = true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _budgetToggle(
                  title: 'Per Person',
                  selected: !_isTotalBudget,
                  onTap: () => setState(() => _isTotalBudget = false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _field(
            controller: _budgetController,
            icon: Icons.currency_rupee,
            hint: _isTotalBudget
                ? 'Total budget for the group (₹)'
                : 'Budget per person (₹)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          _label('Starting location'),
          _field(
            controller: _locationController,
            icon: Icons.location_on_outlined,
            hint: 'Enter your current location',
          ),
          const SizedBox(height: 16),
          _label('Where would you like to go?'),
          _field(
            controller: _destinationController,
            icon: Icons.explore_outlined,
            hint: 'Choose destination or explore nearby',
          ),
          const SizedBox(height: 16),
          _label('Number of travellers'),
          _field(
            controller: _travellersController,
            icon: Icons.people_outline,
            hint: 'Enter number of people',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _label('Maximum travel distance'),
          _field(
            controller: _distanceController,
            icon: Icons.route_outlined,
            hint: 'How far can you travel? (km)',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _onFindTrip,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Find My Trip',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary, size: 21),
        hintText: hint,
      ),
    );
  }

  Widget _budgetToggle({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.mint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
