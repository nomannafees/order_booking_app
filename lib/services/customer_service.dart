import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/customer_model.dart';
import '../core/network/api_exception.dart';
import '../core/storage/token_storage.dart';
import '../models/customer_detail_model.dart';

// One page of customers, plus whether there is another page after it
class CustomerPage {
  final List<CustomerModel> customers;
  final bool hasMore;

  const CustomerPage({required this.customers, required this.hasMore});
}

class CustomerService {

  Future<CustomerPage> getPage(
      int page, {
        String search = '',
        String balance = 'all',
      }) async {
    final query = {
      'page': '$page',
      'balance': balance,
      if (search.isNotEmpty) 'search': search,
    };

    final url = Uri.parse(ApiConstants.customers)
        .replace(queryParameters: query)
        .toString();

    final body = await ApiClient().get(url);

    final customers = listFromResponse(body)
        .map((item) => CustomerModel.fromJson(
      item as Map<String, dynamic>,
    ))
        .toList();

    return CustomerPage(
      customers: customers,
      hasMore: _hasMore(body, page, customers.length),
    );
  }

  // Details and account summary of one customer
  Future<CustomerDetail> getDetail(String customerId) async {
    final bookerId = await TokenStorage.readBookerID(); // saved at login

    final body = await ApiClient().get(
      ApiConstants.customerDetail(customerId, bookerId: bookerId),
    );

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiException('The customer details were not understood.');
    }
    return CustomerDetail.fromJson(data);
  }

  // Checks the pagination info the server sends
  bool _hasMore(Map<String, dynamic> body, int page, int received) {
    // Laravel puts it in the body, in body["data"], or in body["meta"]
    final sources = <Map>[body];
    final data = body['data'];
    final meta = body['meta'];
    if (data is Map) sources.add(data);
    if (meta is Map) sources.add(meta);

    for (final source in sources) {
      if (source.containsKey('next_page_url')) {
        return source['next_page_url'] != null;
      }
      if (source['last_page'] != null) {
        final lastPage = int.tryParse('${source['last_page']}') ?? page;
        return page < lastPage;
      }
    }

    // No pagination info found: keep going until a page comes back empty
    return received > 0;
  }
}