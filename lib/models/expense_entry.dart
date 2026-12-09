const List<String> kExpenseCategories = [
  'Transport',
  'Stay',
  'Food',
  'Activities',
  'Shopping',
  'Other',
];

/// One real amount spent on a trip (compared against the planned budget).
class ExpenseEntry {
  final String id;
  final String bookingId;
  final String category;
  final double amount;
  final String note;
  final String paidBy;
  final DateTime date;

  const ExpenseEntry({
    required this.id,
    required this.bookingId,
    required this.category,
    required this.amount,
    this.note = '',
    this.paidBy = '',
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingId': bookingId,
    'category': category,
    'amount': amount,
    'note': note,
    'paidBy': paidBy,
    'date': date.toIso8601String(),
  };

  factory ExpenseEntry.fromJson(Map<String, dynamic> j) => ExpenseEntry(
    id: j['id'] as String,
    bookingId: j['bookingId'] as String,
    category: j['category'] as String,
    amount: (j['amount'] as num).toDouble(),
    note: j['note'] as String? ?? '',
    paidBy: j['paidBy'] as String? ?? '',
    date: DateTime.parse(j['date'] as String),
  );
}
