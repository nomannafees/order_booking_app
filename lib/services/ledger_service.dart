import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';
import '../models/ledger_entry_model.dart';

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
}