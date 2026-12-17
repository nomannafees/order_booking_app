import '../models/ledger_entry_model.dart';

class LedgerService {
  // All debit and credit entries of one customer.
  // TODO: replace the sample list with the real API call when the API is ready
  Future<List<LedgerEntry>> getEntries(String customerId) async {
    await Future.delayed(const Duration(milliseconds: 600)); // fake waiting

    return [
      LedgerEntry(
        isDebit: true,
        amount: 350,
        dateTime: DateTime(2026, 12, 16, 11, 30),
        note: 'Sale INV-1003',
      ),
      LedgerEntry(
        isDebit: false,
        amount: 5000,
        dateTime: DateTime(2026, 12, 14, 16, 5),
        note: 'Cash payment',
      ),
      LedgerEntry(
        isDebit: true,
        amount: 12500,
        dateTime: DateTime(2026, 12, 10, 9, 45),
        note: 'Sale INV-1002',
      ),
      LedgerEntry(
        isDebit: false,
        amount: 8400,
        dateTime: DateTime(2026, 12, 3, 14, 20),
        note: 'Bank transfer',
      ),
      LedgerEntry(
        isDebit: true,
        amount: 8400,
        dateTime: DateTime(2026, 12, 2, 12, 10),
        note: 'Sale INV-1001',
      ),
    ];
  }
}