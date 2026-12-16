class BookerModel {
  final String id;
  final String name;

  const BookerModel({required this.id, required this.name});

  factory BookerModel.fromJson(Map<String, dynamic> json) {
    return BookerModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}