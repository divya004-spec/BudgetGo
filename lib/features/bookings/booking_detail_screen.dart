import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/booking.dart';
import '../../services/contact_service.dart';
import '../../state/app_state.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;
  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final b = state.bookingById(bookingId);
    if (b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking')),
        body: const Center(child: Text('This booking was deleted.')),
      );
    }

    final spent = state.spentFor(b.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking details'),
        actions: [
          IconButton(
            tooltip: 'Delete booking',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, state, b),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoChip(
                  label: b.status.label,
                  color: Colors.white,
                  icon: Icons.flag_outlined,
                ),
                const SizedBox(height: 12),
                Text(
                  b.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${b.providerName} · ${b.destinationName}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 14),
                Text(
                  formatInr(b.totalAmount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${formatInr(b.perPerson)} per person · ${b.priceStatus.label}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (!b.priceStatus.isFromProvider) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'This amount is a BudgetGo planning figure, not confirmed by '
                'the operator. Use "Mark as confirmed" once you have their '
                'final price.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _card([
            _row(
              Icons.calendar_today_outlined,
              'Travel date',
              formatDate(b.travelDate),
            ),
            _row(Icons.people_outline, 'Travellers', '${b.travellers}'),
            _row(
              Icons.phone_android,
              'Booked',
              b.source == BookingSource.inApp
                  ? 'In BudgetGo (request)'
                  : 'External agent / provider',
            ),
            if (b.leadName.isNotEmpty)
              _row(Icons.person_outline, 'Lead traveller', b.leadName),
            if (b.leadPhone.isNotEmpty)
              _row(Icons.phone_outlined, 'Phone', b.leadPhone),
            _row(Icons.receipt_long_outlined, 'Spent so far', formatInr(spent)),
          ]),
          if (b.plannedBreakdown.isNotEmpty) ...[
            const SizedBox(height: 14),
            _card([
              const Text(
                'Planned budget split',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 8),
              for (final e in b.plannedBreakdown.entries)
                _row(expenseCategoryIcon(e.key), e.key, formatInr(e.value)),
            ]),
          ],
          if (b.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            _card([
              const Text(
                'Notes',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(b.notes),
            ]),
          ],
          const SizedBox(height: 14),
          SwitchListTile(
            value: b.paid,
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            title: const Text('Payment made'),
            subtitle: const Text('Mark once you have paid the operator'),
            onChanged: (v) => state.updateBooking(b.copyWith(paid: v)),
          ),
          const SizedBox(height: 8),
          ..._actions(context, state, b),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context, AppState state, Booking b) {
    final w = <Widget>[];
    if (b.status == BookingStatus.requested) {
      w.add(
        PrimaryButton(
          label: 'Mark as confirmed',
          icon: Icons.verified_outlined,
          onPressed: () => _confirmBooking(context, state, b),
        ),
      );
      w.add(const SizedBox(height: 10));
    }
    if (b.status == BookingStatus.confirmed) {
      w.add(
        PrimaryButton(
          label: 'Mark trip completed',
          icon: Icons.flag,
          onPressed: () {
            state.updateBooking(b.copyWith(status: BookingStatus.completed));
            showSnack(context, 'Trip marked as completed');
          },
        ),
      );
      w.add(const SizedBox(height: 10));
    }
    if (b.status != BookingStatus.cancelled) {
      w.add(
        PrimaryButton(
          label: 'Track expenses',
          icon: Icons.account_balance_wallet_outlined,
          outlined: true,
          onPressed: () {
            state.selectBooking(b.id);
            Navigator.pop(context);
            state.goToTab(3);
          },
        ),
      );
      w.add(const SizedBox(height: 10));
    }
    final site = b.providerWebsite;
    if (site != null) {
      w.add(
        PrimaryButton(
          label: 'Open ${b.providerName} website',
          icon: Icons.open_in_new,
          outlined: true,
          onPressed: () => openWebsite(site),
        ),
      );
      w.add(const SizedBox(height: 10));
    }
    if (b.status == BookingStatus.requested ||
        b.status == BookingStatus.confirmed) {
      w.add(
        TextButton.icon(
          onPressed: () => _confirmCancel(context, state, b),
          icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
          label: const Text(
            'Cancel booking',
            style: TextStyle(color: AppColors.danger),
          ),
        ),
      );
    }
    if (b.status == BookingStatus.cancelled) {
      w.add(
        TextButton.icon(
          onPressed: () =>
              state.updateBooking(b.copyWith(status: BookingStatus.requested)),
          icon: const Icon(Icons.restore),
          label: const Text('Restore booking'),
        ),
      );
    }
    w.add(
      TextButton.icon(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: _shareText(b)));
          if (!context.mounted) return;
          showSnack(context, 'Booking summary copied');
        },
        icon: const Icon(Icons.copy),
        label: const Text('Copy booking summary'),
      ),
    );
    return w;
  }

  String _shareText(Booking b) =>
      '${b.title} with ${b.providerName}\n${b.destinationName}, ${formatDate(b.travelDate)}\n'
      '${b.travellers} travellers · ${formatInr(b.totalAmount)} (${b.priceStatus.label})';

  Future<void> _confirmBooking(
    BuildContext context,
    AppState state,
    Booking b,
  ) async {
    final controller = TextEditingController(
      text: b.totalAmount.round().toString(),
    );
    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmed price'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter the final total the operator confirmed.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.currency_rupee, size: 20),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              final v = double.tryParse(controller.text.trim());
              if (v == null || v <= 0) return;
              Navigator.pop(dialogContext, v);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (amount == null || !context.mounted) return;
    state.updateBooking(
      b.copyWith(
        status: BookingStatus.confirmed,
        priceStatus: PriceStatus.confirmed,
        totalAmount: amount,
      ),
    );
    showSnack(context, 'Booking confirmed at ${formatInr(amount)}');
  }

  Future<void> _confirmCancel(
    BuildContext context,
    AppState state,
    Booking b,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: const Text(
          'It moves to the Cancelled tab. Remember to also tell the operator.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (ok == true) {
      state.updateBooking(b.copyWith(status: BookingStatus.cancelled));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppState state,
    Booking b,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking?'),
        content: const Text(
          'This also deletes its expenses and cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      state.deleteBooking(b.id);
      Navigator.pop(context);
    }
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.grey)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
