import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/count_stepper.dart';
import '../../core/widgets/picker_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../data/places_data.dart';
import '../../data/trips_data.dart';
import '../../models/user_profile.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../trips/trip_details_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final profile = state.profile;
    final home = placeById(profile.homeCityId);
    final planned = state.bookings.fold<double>(
      0,
      (sum, b) => sum + b.totalAmount,
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const Text(
            'My profile',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 14),
          _headerCard(context, state, profile, home?.name ?? 'Mumbai'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _stat('Bookings', '${state.bookings.length}')),
              const SizedBox(width: 10),
              Expanded(
                child: _stat('Saved trips', '${state.savedTripIds.length}'),
              ),
              const SizedBox(width: 10),
              Expanded(child: _stat('Planned', formatInr(planned))),
            ],
          ),
          const SizedBox(height: 24),
          const SectionTitle(
            title: 'Travel preferences',
            subtitle: 'Used as defaults on the Home screen.',
          ),
          const SizedBox(height: 12),
          _defaultsCard(context, state, profile),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in kTravelStyles)
                FilterChip(
                  label: Text(s),
                  selected: profile.styles.contains(s),
                  showCheckmark: false,
                  selectedColor: AppColors.mint,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  onSelected: (on) {
                    final list = List<String>.from(profile.styles);
                    if (on) {
                      list.add(s);
                    } else {
                      list.remove(s);
                    }
                    state.updateProfile(profile.copyWith(styles: list));
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          SectionTitle(
            title: 'Saved travellers',
            subtitle: 'Quickly add people to bookings and expenses.',
            actionLabel: 'Add',
            onAction: () => _showAddTraveller(context),
          ),
          const SizedBox(height: 8),
          if (state.travellers.isEmpty)
            _hint('No saved travellers yet.')
          else
            for (final t in state.travellers)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.mint,
                    child: Text(
                      t.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: AppColors.primary),
                    ),
                  ),
                  title: Text(t.name),
                  subtitle: Text(
                    [
                      if (t.relation.isNotEmpty) t.relation,
                      if (t.phone.isNotEmpty) t.phone,
                    ].join(' · '),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => state.removeTraveller(t.id),
                  ),
                ),
              ),
          const SizedBox(height: 24),
          const SectionTitle(
            title: 'Saved trips',
            subtitle: 'Tap the heart on a trip to save it.',
          ),
          const SizedBox(height: 8),
          ..._savedTrips(context, state),
          const SizedBox(height: 24),
          const SectionTitle(title: 'Data & about'),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Load sample data',
            icon: Icons.dataset_outlined,
            outlined: true,
            onPressed: () {
              state.loadDemoData();
              showSnack(context, 'Sample bookings and expenses added');
            },
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Clear all my data',
            icon: Icons.delete_sweep_outlined,
            outlined: true,
            onPressed: () => _confirmClear(context, state),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'BudgetGo v1.0.0\n\n'
              'Operator names and websites are real. Prices are estimates or '
              'operator-listed prices taken from public pages and can change, '
              'so always confirm with the operator before paying. Your data is '
              'stored only on this phone.',
              style: TextStyle(fontSize: 12.5, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  Widget _headerCard(
    BuildContext context,
    AppState state,
    UserProfile p,
    String homeName,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              state.displayName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name.trim().isEmpty ? 'Add your name' : p.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  p.phone.isEmpty ? 'No phone added' : p.phone,
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  'Home city: $homeName',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _showEditProfile(context),
            icon: const Icon(Icons.edit_outlined, color: AppColors.orange),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.grey, fontSize: 12),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultsCard(BuildContext context, AppState state, UserProfile p) {
    final home = placeById(p.homeCityId);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Home city',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          PickerField(
            icon: Icons.home_outlined,
            text: home?.name ?? 'Mumbai',
            onTap: () async {
              final picked = await showPlacePicker(
                context,
                title: 'Home city',
                places: kOrigins,
                selectedId: p.homeCityId,
              );
              if (picked != null) {
                state.updateProfile(p.copyWith(homeCityId: picked.id));
              }
            },
          ),
          const SizedBox(height: 14),
          const Text(
            'Usual number of travellers',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          CountStepper(
            value: p.defaultTravellers,
            onChanged: (v) =>
                state.updateProfile(p.copyWith(defaultTravellers: v)),
          ),
          const SizedBox(height: 14),
          const Text(
            'Usual budget type',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: Colors.white,
              ),
              segments: const [
                ButtonSegment(value: true, label: Text('Total')),
                ButtonSegment(value: false, label: Text('Per person')),
              ],
              selected: {p.defaultBudgetIsTotal},
              onSelectionChanged: (s) => state.updateProfile(
                p.copyWith(defaultBudgetIsTotal: s.first),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _savedTrips(BuildContext context, AppState state) {
    final ids = state.savedTripIds.toList();
    if (ids.isEmpty) return [_hint('No saved trips yet.')];
    final query = state.queryOrDefault;
    final widgets = <Widget>[];
    for (final id in ids) {
      final trip = tripById(id);
      if (trip == null) continue;
      final r = TripSearchService.evaluate(trip, query);
      if (r == null) continue;
      widgets.add(
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: ListTile(
            leading: Icon(
              tripCategoryIcon(trip.category),
              color: tripCategoryColor(trip.category),
            ),
            title: Text(trip.title),
            subtitle: Text(
              '${r.provider.name} · ${formatInr(r.total)} for ${r.travellers}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.favorite, color: AppColors.danger),
              onPressed: () => state.toggleSaved(trip.id),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    TripDetailsScreen(tripId: trip.id, query: query),
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _hint(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(text, style: const TextStyle(color: AppColors.grey)),
    );
  }

  // ---------------------------------------------------------------------
  Future<void> _confirmClear(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This deletes your profile, bookings, expenses and saved trips from this phone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) state.clearAll();
  }

  Future<void> _showEditProfile(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _EditProfileSheet(),
    );
  }

  Future<void> _showAddTraveller(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _AddTravellerSheet(),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile;
    _name = TextEditingController(text: p.name);
    _phone = TextEditingController(text: p.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    state.updateProfile(
      state.profile.copyWith(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit profile',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Please enter your name' : null,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
                hintText: 'Your name',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.phone_outlined,
                  color: AppColors.primary,
                ),
                hintText: 'Mobile number',
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Save', icon: Icons.check, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _AddTravellerSheet extends StatefulWidget {
  const _AddTravellerSheet();

  @override
  State<_AddTravellerSheet> createState() => _AddTravellerSheetState();
}

class _AddTravellerSheetState extends State<_AddTravellerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _relation = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _relation.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppState>().addTraveller(
      _name.text,
      _relation.text,
      _phone.text,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add traveller',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Please enter a name' : null,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
                hintText: 'Name',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _relation,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.group_outlined,
                  color: AppColors.primary,
                ),
                hintText: 'Relation (friend, sister...)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                prefixIcon: Icon(
                  Icons.phone_outlined,
                  color: AppColors.primary,
                ),
                hintText: 'Phone (optional)',
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Save traveller',
              icon: Icons.check,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
