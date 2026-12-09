import '../core/constants/api_constants.dart';

class ProductModel {
  final String id;
  final String name;
  final String unitInPacking;
  final String salePrice;
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.name,
    required this.unitInPacking,
    required this.salePrice,
    this.imageUrl,
  });
// Price as a number, used for totals
  double get price => double.tryParse(salePrice) ?? 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      unitInPacking: json['unit_in_packing']?.toString() ?? '',
      salePrice: json['sale_price']?.toString() ?? '',
      imageUrl: ApiConstants.imageUrl(json['image'] ?? json['image_url']),
    );
  }
}