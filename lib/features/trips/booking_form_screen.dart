import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/count_stepper.dart';
import '../../core/widgets/picker_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/trips_data.dart';
import '../../models/booking.dart';
import '../../models/search_query.dart';
import '../../models/trip.dart';
import '../../services/contact_service.dart';
import '../../services/trip_search_service.dart';
import '../../state/app_state.dart';
import '../../core/utils/ui_helpers.dart';

/// In-app booking request. BudgetGo has no payment backend yet, so the
/// request is saved on the device and the operator must confirm it.
class BookingFormScreen extends StatefulWidget {
  final String tripId;
  final SearchQuery query;

  const BookingFormScreen({
    super.key,
    required this.tripId,
    required this.query,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _notesController = TextEditingController();

  late int _travellers;
  DateTime? _date;
  bool _agreed = false;
  final Set<String> _selectedTravellerIds = {};

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _nameController = TextEditingController(text: state.profile.name);
    _phoneController = TextEditingController(text: state.profile.phone);
    _travellers = widget.query.travellers;
    _date = widget.query.travelDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  TripResult? _result() {
    final trip = tripById(widget.tripId);
    if (trip == null) return null;
    return TripSearchService.evaluate(
      trip,
      widget.query.copyWith(travellers: _travellers),
    );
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      showSnack(context, 'Please choose your travel date.');
      return;
    }
    if (!_agreed) {
      showSnack(context, 'Please tick the confirmation box.');
      return;
    }
    final result = _result();
    if (result == null) return;

    final state = context.read<AppState>();
    final names = state.travellers
        .where((t) => _selectedTravellerIds.contains(t.id))
        .map((t) => t.name)
        .toList();
    final notes = [
      if (names.isNotEmpty) 'Travelling with: ${names.join(', ')}',
      if (_notesController.text.trim().isNotEmpty) _notesController.text.trim(),
    ].join('\n');

    final booking = Booking(
      id: state.newBookingId(),
      source: BookingSource.inApp,
      status: BookingStatus.requested,
      priceStatus: result.trip.priceKind == PriceKind.listed
          ? PriceStatus.listed
          : PriceStatus.estimated,
      title: result.trip.title,
      providerName: result.provider.name,
      providerWebsite: result.provider.website,
      destinationName: result.destination.name,
      travellers: _travellers,
      travelDate: _date!,
      totalAmount: result.total,
      plannedBreakdown: result.groupBreakdown,
      leadName: _nameController.text.trim(),
      leadPhone: _phoneController.text.trim(),
      notes: notes,
      tripId: result.trip.id,
      createdAt: DateTime.now(),
    );
    state.addBooking(booking);

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Booking request saved'),
        content: Text(
          'Your request for ${result.trip.title} is saved in Bookings with '
          'status "Requested".\n\nNext step: contact ${result.provider.name} '
          'to confirm availability and the final price. You can then mark it '
          'as confirmed.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await openWebsite(result.provider.website);
            },
            child: const Text('Open website'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('View bookings'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    state.goToTab(2);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final result = _result();
    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book in app')),
        body: const Center(child: Text('Trip not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Book in app')),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summary(result),
              const SizedBox(height: 20),
              const Text(
                'Lead traveller',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (v) => (v ?? '').trim().length < 2
                    ? 'Enter the traveller name'
                    : null,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Full name',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                ],
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  return digits.length < 10
                      ? 'Enter a valid phone number'
                      : null;
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Mobile number',
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Travel date',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              PickerField(
                icon: Icons.calendar_month_outlined,
                text: _date == null ? 'Pick a date' : formatDate(_date!),
                isPlaceholder: _date == null,
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              const Text(
                'Number of travellers',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              CountStepper(
                value: _travellers,
                onChanged: (v) => setState(() {
                  _travellers = v;
                }),
              ),
              if (state.travellers.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Travelling with (saved travellers)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in state.travellers)
                      FilterChip(
                        label: Text(t.name),
                        selected: _selectedTravellerIds.contains(t.id),
                        selectedColor: AppColors.mint,
                        onSelected: (on) => setState(() {
                          if (on) {
                            _selectedTravellerIds.add(t.id);
                          } else {
                            _selectedTravellerIds.remove(t.id);
                          }
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Notes for the operator (food, pickup point...)',
                ),
              ),
              const SizedBox(height: 14),
              CheckboxListTile(
                value: _agreed,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _agreed = v ?? false),
                title: const Text(
                  'I understand this saves a booking request on my phone. '
                  'The operator must confirm availability and the final price.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Save booking request',
                icon: Icons.check,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(TripResult r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.trip.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(
            '${r.provider.name} · ${r.destination.name}',
            style: const TextStyle(color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          Text(
            formatInr(r.total),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${formatInr(r.perPersonTotal)} per person × ${r.travellers} · ${r.trip.priceKind.label.toLowerCase()}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
