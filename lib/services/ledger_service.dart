import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';
import '../models/ledger_entry_model.dart';

class LedgerPage {
  final CustomerLedger ledger; // totals and the entries of this page
  final bool hasMore;

  const LedgerPage({required this.ledger, required this.hasMore});
}

class LedgerService {
  // Opening balance, sales and payments of one customer
  Future<CustomerLedger> getLedger(String customerId) async {
    final bookerId = await TokenStorage.readBookerID(); // saved at login

    final body = await ApiClient().get(
      ApiConstants.customerTransactions(customerId, bookerId: bookerId),
    );

    if (body['transactions'] is! List) {
      throw const ApiException('The transactions were not understood.');
    }
    return CustomerLedger.fromJson(body);
  }
  // Receives a payment from a customer against one booker
  Future<void> receivePayment({
    required String customerId,
    required String bookerId,
    required double amount,
    String note = '',
  }) async {
    final now = DateTime.now();
    final date = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    await ApiClient().post(
      ApiConstants.receivePayment,
      body: {
        'customer_id': int.tryParse(customerId) ?? customerId,
        'booker_id': int.tryParse(bookerId) ?? bookerId,
        'amount': amount,
        'payment_date': date, // today, e.g. 2026-12-22
        'payment_method': 'cash',
        'note': note.isEmpty ? 'Payment received' : note,
      },
    );
  }
  static const pageSize = 20;

  // One page of 20 lines. type: 'all', 'debit' or 'credit'.
  // Future<LedgerPage> getLedgerPage(
  //     String customerId,
  //     int page, {
  //       String? date,
  //       String type = 'all',
  //     }) async {
  //   final bookerId = await TokenStorage.readBookerID();
  //
  //   final body = await ApiClient().get(
  //     ApiConstants.customerTransactions(
  //       customerId,
  //       bookerId: bookerId,
  //       page: page,
  //       perPage: pageSize,
  //       date: date,
  //       type: type == 'all' ? null : type,
  //     ),
  //   );
  //
  //   if (body['transactions'] is! List) {
  //     throw const ApiException('The transactions were not understood.');
  //   }
  //
  //   final ledger = CustomerLedger.fromJson(body);
  //   final received = ledger.entries.length;
  //
  //   return LedgerPage(
  //     ledger: ledger,
  //     // a page shorter than 20 is always the last one
  //     hasMore: hasMorePages(body, page, received) && received >= pageSize,
  //   );
  // }

  Future<LedgerPage> getLedgerPage(
      String customerId,
      int page, {
        String? fromDate,
        String? toDate,
        String type = 'all',
      }) async {
    final bookerId = await TokenStorage.readBookerID();

    final body = await ApiClient().get(
      ApiConstants.customerTransactions(
        customerId,
        bookerId: bookerId,
        page: page,
        perPage: pageSize,
        fromDate: fromDate,
        toDate: toDate,
        type: type == 'all' ? null : type,
      ),
    );

    if (body['transactions'] is! List) {
      throw const ApiException(
        'The transactions were not understood.',
      );
    }

    final ledger = CustomerLedger.fromJson(body);

    final pagination = body['pagination'];

    final hasMore = pagination is Map
        ? pagination['has_more_pages'] == true
        : false;

    return LedgerPage(
      ledger: ledger,
      hasMore: hasMore,
    );
  }

}