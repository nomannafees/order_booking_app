import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/booker_model.dart';

class BookerService {
  // All bookers (only the owner uses this)
  Future<List<BookerModel>> getBookers() async {
    final body = await ApiClient().get(ApiConstants.bookers);

    return listFromResponse(body)
        .map((item) => BookerModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}