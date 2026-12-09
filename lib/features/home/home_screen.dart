import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/count_stepper.dart';
import '../../core/widgets/picker_field.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/trip_card.dart';
import '../../data/places_data.dart';
import '../../data/providers_data.dart';
import '../../data/trips_data.dart';
import '../../models/place.dart';
import '../../models/search_query.dart';
import '../../models/travel_provider.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../providers/provider_screen.dart';
import '../trips/trip_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _budgetController = TextEditingController();

  bool _isTotal = true;
  late Place _origin;
  Place? _destination; // null = anywhere nearby
  int _travellers = 2;
  double _distance = 300;
  DateTime? _date;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final q = state.query;
    final profile = state.profile;
    if (q != null) {
      _isTotal = q.budgetIsTotal;
      _origin = placeById(q.originId) ?? placeById('mumbai')!;
      _destination = q.destinationId == null
          ? null
          : placeById(q.destinationId!);
      _travellers = q.travellers;
      _distance = q.maxDistanceKm.toDouble().clamp(50.0, 800.0).toDouble();
      _date = q.travelDate;
      if (q.budgetAmount != null) {
        _budgetController.text = q.budgetAmount!.round().toString();
      }
    } else {
      _isTotal = profile.defaultBudgetIsTotal;
      _origin = placeById(profile.homeCityId) ?? placeById('mumbai')!;
      _travellers = profile.defaultTravellers;
    }
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  double? get _enteredBudget => double.tryParse(_budgetController.text.trim());

  String? _validateBudget(String? v) {
    final value = double.tryParse((v ?? '').trim());
    if (value == null || value <= 0) return 'Enter your budget in rupees';
    if (value < 100) return 'Budget looks too small';
    return null;
  }

  Future<void> _pickOrigin() async {
    final p = await showPlacePicker(
      context,
      title: 'Starting location',
      places: kOrigins,
      selectedId: _origin.id,
    );
    if (p != null) setState(() => _origin = p);
  }

  Future<void> _pickDestination() async {
    final p = await showPlacePicker(
      context,
      title: 'Where would you like to go?',
      places: TripSearchService.destinationsWithTrips(),
      selectedId: _destination?.id ?? kAnywhereId,
      extraFirst: kAnywhere,
    );
    if (p == null) return;
    setState(() => _destination = p.id == kAnywhereId ? null : p);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 7)),
      firstDate: dateOnly(now),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _findTrips() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final query = SearchQuery(
      originId: _origin.id,
      destinationId: _destination?.id,
      budgetAmount: _enteredBudget,
      budgetIsTotal: _isTotal,
      travellers: _travellers,
      maxDistanceKm: _distance.round(),
      travelDate: _date,
    );
    final state = context.read<AppState>();
    state.setQuery(query);
    state.goToTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(state),
            const SizedBox(height: 20),
            _banner(),
            const SizedBox(height: 24),
            const SectionTitle(
              title: 'Plan your trip',
              subtitle: 'Tell us your budget and travel preferences.',
            ),
            const SizedBox(height: 14),
            _form(),
            const SizedBox(height: 28),
            const SectionTitle(
              title: 'Real travel operators',
              subtitle: 'National brands, small local operators and MTDC.',
            ),
            const SizedBox(height: 12),
            _providers(),
            const SizedBox(height: 28),
            SectionTitle(
              title: 'Cheapest from ${_origin.name}',
              subtitle:
                  'For $_travellers ${_travellers == 1 ? 'traveller' : 'travellers'}, lowest total first.',
            ),
            const SizedBox(height: 12),
            _cheapest(),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  Widget _header(AppState state) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${state.displayName}!',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Where are we going today?',
                style: TextStyle(color: AppColors.grey),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => state.goToTab(4),
          child: CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Text(
              state.displayName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _banner() {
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
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'I have ₹X. Where can I go, with whom, and what do I get?',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    final budget = _enteredBudget;
    final total = budget == null
        ? null
        : (_isTotal ? budget : budget * _travellers);
    final perPerson = total == null ? null : total / _travellers;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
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
                  child: _toggle(
                    'Total budget',
                    _isTotal,
                    () => setState(() => _isTotal = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _toggle(
                    'Per person',
                    !_isTotal,
                    () => setState(() => _isTotal = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _validateBudget,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.currency_rupee,
                  color: AppColors.primary,
                  size: 21,
                ),
                hintText: _isTotal
                    ? 'Total budget for the whole group'
                    : 'Budget for each person',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [3000, 5000, 10000, 20000].map((v) {
                return ActionChip(
                  label: Text(formatInr(v)),
                  backgroundColor: AppColors.mint,
                  side: BorderSide.none,
                  onPressed: () => setState(() {
                    _budgetController.text = v.toString();
                  }),
                );
              }).toList(),
            ),
            if (total != null && perPerson != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Group budget ${formatInr(total)}  ·  ${formatInr(perPerson)} per person',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _label('Starting location'),
            PickerField(
              icon: Icons.location_on_outlined,
              text: _origin.name,
              onTap: _pickOrigin,
            ),
            const SizedBox(height: 16),
            _label('Where would you like to go?'),
            PickerField(
              icon: Icons.explore_outlined,
              text: _destination?.name ?? 'Anywhere nearby',
              onTap: _pickDestination,
            ),
            const SizedBox(height: 16),
            _label('Number of travellers'),
            CountStepper(
              value: _travellers,
              onChanged: (v) => setState(() => _travellers = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Maximum travel distance',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '${_distance.round()} km',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _distance,
              min: 50,
              max: 800,
              divisions: 30,
              label: '${_distance.round()} km',
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() => _distance = v),
            ),
            if (_destination != null)
              const Text(
                'A chosen destination ignores the distance limit.',
                style: TextStyle(color: AppColors.grey, fontSize: 12),
              ),
            const SizedBox(height: 12),
            _label('Travel date (optional)'),
            PickerField(
              icon: Icons.calendar_month_outlined,
              text: _date == null ? 'Pick a date' : formatDate(_date!),
              isPlaceholder: _date == null,
              onTap: _pickDate,
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: _findTrips,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Find My Trip',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  Widget _toggle(String title, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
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

  Widget _providers() {
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kProviders.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _providerCard(kProviders[i]),
      ),
    );
  }

  Widget _providerCard(TravelProvider p) {
    final count = kTrips.where((t) => t.providerId == p.id).length;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProviderScreen(providerId: p.id)),
      ),
      child: Container(
        width: 224,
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
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    p.initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              p.type.label,
              style: const TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                p.tagline,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.grey, fontSize: 12.5),
              ),
            ),
            Text(
              '$count ${count == 1 ? 'trip' : 'trips'} in BudgetGo',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cheapest() {
    final query = SearchQuery(
      originId: _origin.id,
      travellers: _travellers,
      maxDistanceKm: 100000,
    );
    final results = TripSearchService.search(
      query,
      includeOver: true,
      sort: SortMode.priceLow,
    ).take(3).toList();

    return Column(
      children: [
        for (final r in results) ...[
          TripCard(
            result: r,
            compact: true,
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
    );
  }
}
