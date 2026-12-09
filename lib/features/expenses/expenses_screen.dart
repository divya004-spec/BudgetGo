import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/booking.dart';
import '../../models/expense_entry.dart';
import '../../state/app_state.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final booking = state.selectedBooking;

    if (booking == null) {
      return SafeArea(
        child: EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Nothing to track yet',
          message:
              'Expenses are tracked against a trip. Book or add a trip '
              'first, or load sample data to see how it works.',
          actionLabel: 'Load sample data',
          onAction: state.loadDemoData,
        ),
      );
    }

    final spent = state.spentFor(booking.id);
    final planned = booking.totalAmount;
    final remaining = planned - spent;
    final over = remaining < 0;
    final progress = planned <= 0
        ? 0.0
        : (spent / planned).clamp(0.0, 1.0).toDouble();
    final entries = state.expensesFor(booking.id);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => _showAddExpense(context, state, booking),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            const Text(
              'Travel expenses',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Planned vs actual spending for each trip.',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 14),
            _tripSelector(context, state, booking),
            const SizedBox(height: 14),
            _summary(booking, planned, spent, remaining, over, progress),
            if (over) ...[
              const SizedBox(height: 12),
              _alert(
                Icons.warning_amber_rounded,
                AppColors.danger,
                'Budget alert: you are ${formatInr(-remaining)} over the planned amount.',
              ),
            ] else if (planned > 0 && spent / planned >= 0.8) ...[
              const SizedBox(height: 12),
              _alert(
                Icons.notifications_active_outlined,
                AppColors.warning,
                'You have used ${(spent / planned * 100).round()}% of the planned budget.',
              ),
            ],
            const SizedBox(height: 20),
            _categoryCard(booking, state),
            const SizedBox(height: 16),
            _groupCard(booking, state, spent),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Expenses',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
                  style: const TextStyle(color: AppColors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'No expenses yet. Tap "Add expense" to record what you spend.',
                  style: TextStyle(color: AppColors.grey),
                ),
              )
            else
              for (final e in entries) _entryTile(context, state, e),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  Widget _tripSelector(BuildContext context, AppState state, Booking current) {
    final choices = state.bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .toList();
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: choices.length < 2
          ? null
          : () async {
              final picked = await showModalBottomSheet<Booking>(
                context: context,
                backgroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                builder: (sheetContext) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                        child: Text(
                          'Choose a trip',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (final b in choices)
                        ListTile(
                          leading: Icon(
                            Icons.luggage_outlined,
                            color: b.id == current.id
                                ? AppColors.primary
                                : AppColors.grey,
                          ),
                          title: Text(b.title),
                          subtitle: Text(
                            '${formatDate(b.travelDate)} · ${formatInr(b.totalAmount)}',
                          ),
                          trailing: b.id == current.id
                              ? const Icon(
                                  Icons.check,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => Navigator.pop(sheetContext, b),
                        ),
                    ],
                  ),
                ),
              );
              if (picked != null) state.selectBooking(picked.id);
            },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.luggage_outlined, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${formatDate(current.travelDate)} · ${current.travellers} travellers',
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            if (choices.length > 1)
              const Icon(Icons.keyboard_arrow_down, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _summary(
    Booking b,
    double planned,
    double spent,
    double remaining,
    bool over,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Remaining budget',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              InfoChip(label: b.priceStatus.label, color: Colors.white),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            over ? '-${formatInr(-remaining)}' : formatInr(remaining),
            style: TextStyle(
              color: over ? const Color(0xFFFFB4A8) : Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            minHeight: 9,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: Colors.white24,
            color: over ? AppColors.danger : AppColors.orange,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _stat('Planned', formatInr(planned))),
              Expanded(child: _stat('Spent', formatInr(spent))),
              Expanded(
                child: _stat(
                  'Used',
                  planned <= 0 ? '-' : '${(spent / planned * 100).round()}%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _alert(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(Booking b, AppState state) {
    final spentBy = state.spentByCategory(b.id);
    final categories = <String>[
      ...b.plannedBreakdown.keys,
      ...kExpenseCategories.where(
        (c) => !b.plannedBreakdown.containsKey(c) && (spentBy[c] ?? 0) > 0,
      ),
    ];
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
            'Planned vs actual',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (b.plannedBreakdown.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'This booking has no category split, so only your actual '
                'spending is shown by category.',
                style: TextStyle(color: AppColors.grey, fontSize: 12.5),
              ),
            ),
          const SizedBox(height: 10),
          if (categories.isEmpty)
            const Text(
              'Add an expense to see the chart.',
              style: TextStyle(color: AppColors.grey),
            ),
          for (final c in categories)
            _categoryRow(c, b.plannedBreakdown[c] ?? 0, spentBy[c] ?? 0),
        ],
      ),
    );
  }

  Widget _categoryRow(String category, double planned, double spent) {
    final isOver = planned > 0 && spent > planned;
    final value = planned > 0
        ? (spent / planned).clamp(0.0, 1.0).toDouble()
        : (spent > 0 ? 1.0 : 0.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                expenseCategoryIcon(category),
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(category)),
              Text(
                planned > 0
                    ? '${formatInr(spent)} / ${formatInr(planned)}'
                    : formatInr(spent),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: isOver ? AppColors.danger : AppColors.charcoal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: value,
            minHeight: 7,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: AppColors.mint,
            color: isOver ? AppColors.danger : AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _groupCard(Booking b, AppState state, double spent) {
    final share = b.travellers <= 0 ? 0.0 : spent / b.travellers;
    final plannedShare = b.perPerson;
    final paidBy = <String, double>{};
    for (final e in state.expensesFor(b.id)) {
      final who = e.paidBy.trim().isEmpty ? 'Not specified' : e.paidBy.trim();
      paidBy[who] = (paidBy[who] ?? 0) + e.amount;
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Group contribution',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _stat2('Planned per person', formatInr(plannedShare)),
              ),
              Expanded(child: _stat2('Spent per person', formatInr(share))),
            ],
          ),
          if (paidBy.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Who paid so far',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            for (final e in paidBy.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(child: Text(e.key)),
                    Text(
                      formatInr(e.value),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _stat2(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.grey, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _entryTile(BuildContext context, AppState state, ExpenseEntry e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(
              expenseCategoryIcon(e.category),
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.note.isEmpty ? e.category : e.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${e.category} · ${formatDate(e.date)}'
                  '${e.paidBy.isEmpty ? '' : ' · paid by ${e.paidBy}'}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            formatInr(e.amount),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.close, size: 18, color: AppColors.grey),
            onPressed: () => state.deleteExpense(e.id),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  Future<void> _showAddExpense(
    BuildContext context,
    AppState state,
    Booking booking,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _AddExpenseSheet(booking: booking),
    );
  }
}

class _AddExpenseSheet extends StatefulWidget {
  final Booking booking;
  const _AddExpenseSheet({required this.booking});

  @override
  State<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<_AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _paidBy = TextEditingController();
  String _category = 'Food';
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final profileName = context.read<AppState>().profile.name.trim();
    _paidBy.text = profileName;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _paidBy.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppState>().addExpense(
      bookingId: widget.booking.id,
      category: _category,
      amount: double.parse(_amount.text.trim()),
      note: _note.text,
      paidBy: _paidBy.text,
      date: _date,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Expense added')));
  }

  @override
  Widget build(BuildContext context) {
    final names = <String>{
      if (widget.booking.leadName.isNotEmpty) widget.booking.leadName,
      ...context.read<AppState>().travellers.map((t) => t.name),
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Add expense',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final c in kExpenseCategories)
                    ChoiceChip(
                      avatar: Icon(
                        expenseCategoryIcon(c),
                        size: 16,
                        color: _category == c
                            ? Colors.white
                            : AppColors.primary,
                      ),
                      label: Text(c),
                      selected: _category == c,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: _category == c
                            ? Colors.white
                            : AppColors.charcoal,
                      ),
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  return (n == null || n <= 0) ? 'Enter the amount' : null;
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.currency_rupee,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Amount spent',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.notes,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'What was it for? (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _paidBy,
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                    size: 21,
                  ),
                  hintText: 'Paid by (optional)',
                ),
              ),
              if (names.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final n in names)
                      ActionChip(
                        label: Text(n),
                        backgroundColor: AppColors.mint,
                        side: BorderSide.none,
                        onPressed: () => setState(() => _paidBy.text = n),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.primary,
                        size: 21,
                      ),
                      const SizedBox(width: 10),
                      Text(formatDate(_date)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Save expense',
                icon: Icons.check,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
