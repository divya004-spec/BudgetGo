import 'package:url_launcher/url_launcher.dart';

import '../core/utils/format.dart';
import '../data/places_data.dart';
import '../models/search_query.dart';
import 'trip_search_service.dart';

/// Opens [url] in the phone's browser. Returns false if nothing could open it.
Future<bool> openWebsite(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

/// Ready-to-send enquiry text the traveller can paste into the operator's
/// website form, WhatsApp or email.
String buildEnquiryMessage(
  TripResult result,
  SearchQuery query,
  String travellerName,
) {
  final b = StringBuffer();
  b.writeln('Hello ${result.provider.name},');
  b.writeln();
  b.writeln(
    'I am interested in "${result.trip.title}" '
    '(${result.trip.durationLabel}) to ${result.destination.name}.',
  );
  b.writeln('- Travellers: ${result.travellers}');
  b.writeln(
    '- Starting from: ${placeById(query.originId)?.name ?? query.originId}',
  );
  if (query.travelDate != null) {
    b.writeln('- Preferred date: ${formatDate(query.travelDate!)}');
  }
  final budget = query.totalBudget;
  if (budget != null) {
    b.writeln('- Group budget: ${formatInr(budget)}');
  }
  b.writeln(
    '- BudgetGo estimate: ${formatInr(result.total)} '
    '(${formatInr(result.perPersonTotal)} per person)',
  );
  b.writeln();
  b.writeln('Could you please confirm availability and the final price?');
  b.writeln();
  b.writeln('Thanks,');
  b.write(travellerName);
  return b.toString();
}
