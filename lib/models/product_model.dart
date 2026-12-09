import 'package:order_booking_app/core/constants/api_constants.dart';

class ProductModel {
  final String id;
  final String name;
  final String price;
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final image = (json['image'] ?? json['image_url'])?.toString();

    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      imageUrl: ApiConstants.imageUrl(json['image'] ?? json['image_url']),
    );
  }
}