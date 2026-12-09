import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_chip.dart';
import '../../models/booking.dart';
import '../../state/app_state.dart';
import 'add_external_booking_screen.dart';
import 'booking_detail_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lists = [
      state.upcomingBookings,
      state.completedBookings,
      state.cancelledBookings,
    ];
    final current = lists[_tab];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExternalBookingScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('External booking'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'My bookings',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'In-app requests and trips you booked elsewhere.',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: AppColors.primary,
                    selectedForegroundColor: Colors.white,
                  ),
                  segments: [
                    ButtonSegment(
                      value: 0,
                      label: Text('Upcoming'),
                    ),
                    ButtonSegment(
                      value: 1,
                      label: Text('Past'),
                    ),
                    ButtonSegment(
                      value: 2,
                      label: Text('Cancelled'),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (s) => setState(() => _tab = s.first),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: current.isEmpty
                  ? _empty(state)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                      itemCount: current.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, i) => _card(context, current[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(AppState state) {
    final noBookingsAtAll = state.bookings.isEmpty;
    if (_tab == 0) {
      return EmptyState(
        icon: Icons.luggage_outlined,
        title: noBookingsAtAll ? 'No bookings yet' : 'No upcoming trips',
        message: noBookingsAtAll
            ? 'Find a trip that fits your budget, or add one you booked '
                  'with an agent. Want to see how it looks first?'
            : 'Find your next trip within budget.',
        actionLabel: noBookingsAtAll ? 'Load sample data' : 'Explore trips',
        onAction: () {
          if (noBookingsAtAll) {
            state.loadDemoData();
          } else {
            state.goToTab(1);
          }
        },
      );
    }
    if (_tab == 1) {
      return const EmptyState(
        icon: Icons.history,
        title: 'No past trips',
        message: 'Completed trips and trips whose date has passed appear here.',
      );
    }
    return const EmptyState(
      icon: Icons.event_busy_outlined,
      title: 'No cancelled bookings',
      message: 'Cancelled bookings are kept here for your records.',
    );
  }

  Widget _card(BuildContext context, Booking b) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookingDetailScreen(bookingId: b.id)),
      ),
      child: Container(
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
                Expanded(
                  child: Text(
                    b.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                InfoChip(
                  label: b.status.label,
                  color: bookingStatusColor(b.status),
                  filled: true,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${b.providerName} · ${b.destinationName}',
              style: const TextStyle(color: AppColors.grey, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  formatDate(b.travelDate),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 14),
                const Icon(
                  Icons.people_outline,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text('${b.travellers}', style: const TextStyle(fontSize: 13)),
                const Spacer(),
                Text(
                  formatInr(b.totalAmount),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                InfoChip(
                  label: b.source == BookingSource.inApp
                      ? 'Booked in app'
                      : 'External booking',
                  color: AppColors.primary,
                  icon: b.source == BookingSource.inApp
                      ? Icons.phone_android
                      : Icons.storefront_outlined,
                ),
                InfoChip(
                  label: b.priceStatus.label,
                  color: b.priceStatus.isFromProvider
                      ? AppColors.success
                      : AppColors.orange,
                ),
                InfoChip(
                  label: b.paid ? 'Paid' : 'Unpaid',
                  color: b.paid ? AppColors.success : AppColors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
