import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/product_model.dart';

class ProductService {
  Future<List<ProductModel>> getByCategory(String categoryId) async {
    final body =
    await ApiClient().get(ApiConstants.categoryProducts(categoryId));

    return listFromResponse(body)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}