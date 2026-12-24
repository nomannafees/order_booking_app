import '../core/constants/api_constants.dart';
import 'package:flutter/foundation.dart';
class ProductModel {
  final String id;
  final String name;
  final String category;
  final String unitInPacking;
  final String salePrice;
  final int? inStock; // null when the API does not send the stock
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.unitInPacking,
    required this.salePrice,
    this.inStock,
    this.imageUrl,
  });

  // Price as a number, used for totals
  double get price => double.tryParse(salePrice) ?? 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    debugPrint('PRODUCT ${json['id']}: image=${json['image']} image_url=${json['image_url']}');
    // "category" is plain text here, but can also be an object with a name
    final category = json['category'];
    final categoryName = category is Map
        ? (category['name']?.toString() ?? '')
        : (category?.toString() ?? '');

    // null means the API did not send the stock, so no stock check is done
    int? stock;
    if (json['in_stock'] != null) {
      stock = (num.tryParse('${json['in_stock']}') ?? 0).floor();
    }

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: categoryName,
      unitInPacking: json['unit_in_packing']?.toString() ?? '',
      salePrice: json['sale_price']?.toString() ?? '',
      inStock: stock,
      imageUrl: ApiConstants.imageUrl(json['image'] ?? json['image_url']),
    );
  }
}