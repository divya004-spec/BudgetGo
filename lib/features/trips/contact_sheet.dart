import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/search_query.dart';
import '../../services/contact_service.dart';
import '../../services/trip_search_service.dart';
import '../bookings/add_external_booking_screen.dart';

/// "Contact provider" flow: open the official website, copy a ready-made
/// enquiry, then record the booking once the traveller has arranged it.
Future<void> showContactSheet(
  BuildContext context, {
  required TripResult result,
  required SearchQuery query,
  required String travellerName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) {
      final message = buildEnquiryMessage(result, query, travellerName);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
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
              const SizedBox(height: 16),
              Text(
                'Contact ${result.provider.name}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Prices in BudgetGo are for planning. Ask the operator '
                'for availability and a confirmed quote.',
                style: TextStyle(color: AppColors.grey),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(message, style: const TextStyle(fontSize: 12.5)),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Open official website',
                icon: Icons.open_in_new,
                onPressed: () async {
                  final ok = await openWebsite(result.provider.website);
                  if (!sheetContext.mounted) return;
                  if (!ok) {
                    showSnack(
                      sheetContext,
                      'Could not open the browser. Visit ${result.provider.website}',
                    );
                  }
                },
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Copy enquiry message',
                icon: Icons.copy,
                outlined: true,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: message));
                  if (!sheetContext.mounted) return;
                  showSnack(
                    sheetContext,
                    'Enquiry copied. Paste it to the operator.',
                  );
                },
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddExternalBookingScreen(
                        providerName: result.provider.name,
                        providerWebsite: result.provider.website,
                        title: result.trip.title,
                        destinationName: result.destination.name,
                        travellers: result.travellers,
                        amount: result.total,
                        date: query.travelDate,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add_task),
                label: const Text('I arranged it: save this booking'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
