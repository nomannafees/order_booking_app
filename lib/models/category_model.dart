import 'package:order_booking_app/core/constants/api_constants.dart';

class CategoryModel {
  final String id;
  final String name;
  final String? imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {

    final image = (json['image'] ?? json['image_url'])?.toString();

    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imageUrl: ApiConstants.imageUrl(json['image'] ?? json['image_url']),
    );
  }
}