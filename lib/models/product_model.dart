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
      imageUrl: (image == null || image.isEmpty) ? null : image,
    );
  }
}