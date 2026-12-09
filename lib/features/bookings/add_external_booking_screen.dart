import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/count_stepper.dart';
import '../../core/widgets/picker_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/providers_data.dart';
import '../../models/booking.dart';
import '../../state/app_state.dart';

/// Save a trip booked outside BudgetGo (travel agent, website, WhatsApp...).
/// Everything can be prefilled when coming from the "Contact" flow.
class AddExternalBookingScreen extends StatefulWidget {
  final String? providerName;
  final String? providerWebsite;
  final String? title;
  final String? destinationName;
  final int? travellers;
  final double? amount;
  final DateTime? date;

  const AddExternalBookingScreen({
    super.key,
    this.providerName,
    this.providerWebsite,
    this.title,
    this.destinationName,
    this.travellers,
    this.amount,
    this.date,
  });

  @override
  State<AddExternalBookingScreen> createState() =>
      _AddExternalBookingScreenState();
}

class _AddExternalBookingScreenState extends State<AddExternalBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _provider;
  late final TextEditingController _title;
  late final TextEditingController _destination;
  late final TextEditingController _amount;
  final _contact = TextEditingController();
  final _notes = TextEditingController();

  int _travellers = 2;
  DateTime? _date;
  bool _confirmedPrice = false;

  @override
  void initState() {
    super.initState();
    _provider = TextEditingController(text: widget.providerName ?? '');
    _title = TextEditingController(text: widget.title ?? '');
    _destination = TextEditingController(text: widget.destinationName ?? '');
    _amount = TextEditingController(
      text: widget.amount == null ? '' : widget.amount!.round().toString(),
    );
    _travellers = widget.travellers ?? 2;
    _date = widget.date;
  }

  @override
  void dispose() {
    _provider.dispose();
    _title.dispose();
    _destination.dispose();
    _amount.dispose();
    _contact.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _provider.clear();
      _title.clear();
      _destination.clear();
      _amount.clear();
      _contact.clear();
      _notes.clear();
      _travellers = 2;
      _date = null;
      _confirmedPrice = false;
    });
    showSnack(context, 'Form cleared');
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 7)),
      firstDate: DateTime(now.year - 1),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) {
      showSnack(context, 'Please choose the travel date.');
      return;
    }
    final state = context.read<AppState>();
    final amount = double.parse(_amount.text.trim());
    final notes = [
      if (_contact.text.trim().isNotEmpty)
        'Agent contact: ${_contact.text.trim()}',
      if (_notes.text.trim().isNotEmpty) _notes.text.trim(),
    ].join('\n');

    String? website = widget.providerWebsite;
    if (website == null) {
      final typed = _provider.text.trim().toLowerCase();
      for (final p in kProviders) {
        if (p.name.toLowerCase() == typed) website = p.website;
      }
    }

    state.addBooking(
      Booking(
        id: state.newBookingId(),
        source: BookingSource.external,
        status: _confirmedPrice
            ? BookingStatus.confirmed
            : BookingStatus.requested,
        priceStatus: _confirmedPrice
            ? PriceStatus.confirmed
            : PriceStatus.quoted,
        title: _title.text.trim(),
        providerName: _provider.text.trim(),
        providerWebsite: website,
        destinationName: _destination.text.trim(),
        travellers: _travellers,
        travelDate: _date!,
        totalAmount: amount,
        leadName: state.profile.name,
        notes: notes,
        createdAt: DateTime.now(),
      ),
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    state.goToTab(2);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('External booking saved')));
  }

  String? _required(String? v, String message) =>
      (v ?? '').trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add external booking'),
        actions: [TextButton(onPressed: _clear, child: const Text('Clear'))],
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ocrCard(),
              const SizedBox(height: 18),
              const Text(
                'Provider or agent',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _provider,
                textCapitalization: TextCapitalization.words,
                validator: (v) => _required(v, 'Enter who you booked with'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.storefront_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'e.g. Veena World, a local agent',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in kProviders)
                    ActionChip(
                      label: Text(p.name),
                      backgroundColor: AppColors.mint,
                      side: BorderSide.none,
                      onPressed: () => setState(() => _provider.text = p.name),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Trip name',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.words,
                validator: (v) => _required(v, 'Give the trip a name'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.luggage_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'e.g. Goa 4D/3N group tour',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Destination',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _destination,
                textCapitalization: TextCapitalization.words,
                validator: (v) => _required(v, 'Enter the destination'),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.place_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Where are you going?',
                ),
              ),
              const SizedBox(height: 16),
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
                'Travellers',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              CountStepper(
                value: _travellers,
                onChanged: (v) => setState(() => _travellers = v),
              ),
              const SizedBox(height: 16),
              const Text(
                'Total amount quoted (₹)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  return (n == null || n <= 0)
                      ? 'Enter the total amount'
                      : null;
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.currency_rupee,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Total for the whole group',
                ),
              ),
              SwitchListTile(
                value: _confirmedPrice,
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.primary,
                title: const Text('Price is confirmed'),
                subtitle: const Text(
                  'Off = still a quote. On = the provider confirmed the booking.',
                ),
                onChanged: (v) => setState(() => _confirmedPrice = v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _contact,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Agent phone or email (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Notes, pickup point, inclusions (optional)',
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save booking',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ocrCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.document_scanner_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scan a quotation photo',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 2),
                Text(
                  'OCR autofill is planned for a later phase. For now, type '
                  'the details below.',
                  style: TextStyle(color: AppColors.grey, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
