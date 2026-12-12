import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/product_model.dart';

class ProductPage {
  final List<ProductModel> products;
  final bool hasMore;

  const ProductPage({required this.products, required this.hasMore});
}

class ProductService {
  Future<List<ProductModel>> getByCategory(String categoryId) async {

    final body =
    await ApiClient().get(ApiConstants.categoryProducts(categoryId));

    return listFromResponse(body)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
  // All products, one page at a time
  // All products, one page at a time, optionally filtered by a search word
  Future<ProductPage> getPage(int page, {String search = ''}) async {
    final query = {
      'page': '$page',
      if (search.isNotEmpty) 'search': search, // change 'search' if your API uses another name
    };

    // replace() safely encodes the text, including Urdu
    final url = Uri.parse(ApiConstants.products)
        .replace(queryParameters: query)
        .toString();

    final body = await ApiClient().get(url);

    final products = listFromResponse(body)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ProductPage(
      products: products,
      hasMore: hasMorePages(body, page, products.length),
    );
  }

  // Products of one category, one page at a time.
  // search: 'all' = every product, empty = the server's default (in stock)
  Future<ProductPage> getCategoryPage(
      String categoryId,
      int page, {
        String search = '',
      }) async {
    final query = {
      'page': '$page',
      if (search.isNotEmpty) 'search': search,
    };

    final url = Uri.parse(ApiConstants.categoryProducts(categoryId))
        .replace(queryParameters: query)
        .toString();

    final body = await ApiClient().get(url);

    final products = listFromResponse(body)
        .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return ProductPage(
      products: products,
      hasMore: hasMorePages(body, page, products.length),
    );
  }
}