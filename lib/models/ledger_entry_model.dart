import '../core/utils/json_helpers.dart';
import '../core/utils/formatters.dart';

// One line of the ledger: opening balance, a sale or a payment
class LedgerEntry {
  final String type; // opening_balance, sale or payment
  final String description;
  final String reference;
  final String paymentMethod; // only for payments, for example "cash"
  final String date; // "2026-12-16", empty for the opening balance
  final double debit;
  final double credit;
  final double balance; // running balance after this line
  final String time;

  const LedgerEntry({
    required this.type,
    required this.description,
    required this.reference,
    required this.paymentMethod,
    required this.date,
    required this.debit,
    required this.credit,
    required this.balance,
    this.time = '',
  });

  bool get isOpening => type == 'opening_balance';
  bool get isDebit => debit > 0;
  double get amount => isDebit ? debit : credit;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      type: jsonText(json['type']),
      description: jsonText(json['description']),
      reference: jsonText(json['reference']),
      paymentMethod: jsonText(json['payment_method']),
      date: jsonText(json['date']),
      debit: jsonDouble(json['debit']),
      credit: jsonDouble(json['credit']),
      balance: jsonDouble(json['balance']),
      time: apiTimeText(
        firstValue(json, ['created_at']) ??
            json['date'],
      ),
    );
  }
}

// The whole response: the totals and the list of lines
class CustomerLedger {
  final double totalDebit;
  final double totalCredit;
  final double closingBalance;
  final List<LedgerEntry> entries;

  const CustomerLedger({
    required this.totalDebit,
    required this.totalCredit,
    required this.closingBalance,
    required this.entries,
  });

  factory CustomerLedger.fromJson(Map<String, dynamic> json) {
    final Map summary = json['summary'] is Map ? json['summary'] : {};
    final List list = json['transactions'] is List ? json['transactions'] : [];

    return CustomerLedger(
      totalDebit: jsonDouble(summary['total_debit']),
      totalCredit: jsonDouble(summary['total_credit']),
      closingBalance: jsonDouble(summary['closing_balance']),
      entries: list
          .map((item) => LedgerEntry.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}