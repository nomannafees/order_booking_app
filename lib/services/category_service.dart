import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/category_model.dart';

class CategoryService {
  Future<List<CategoryModel>> getCategories() async {
    final body = await ApiClient().get(ApiConstants.category);

    return listFromResponse(body)
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}