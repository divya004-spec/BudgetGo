/// Formats a number as Indian rupees with Indian digit grouping,
/// e.g. 123456 -> ₹1,23,456
String formatInr(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    var head = digits.substring(0, digits.length - 3);
    final tail = digits.substring(digits.length - 3);
    final parts = <String>[];
    while (head.length > 2) {
      parts.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    if (head.isNotEmpty) parts.insert(0, head);
    grouped = '${parts.join(',')},$tail';
  }
  return '${negative ? '-' : ''}₹$grouped';
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// e.g. 7 Dec 2026
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Rounds [value] to the nearest [step] (used for estimated transport costs).
double roundToStep(double value, int step) =>
    ((value / step).round() * step).toDouble();
