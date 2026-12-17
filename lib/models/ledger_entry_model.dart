class LedgerEntry {
  final bool isDebit; // true = debit (sale, red), false = credit (payment, green)
  final double amount;
  final DateTime dateTime;
  final String note;

  const LedgerEntry({
    required this.isDebit,
    required this.amount,
    required this.dateTime,
    required this.note,
  });
}