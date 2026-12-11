class UserModel {
  final String id;
  final String name;
  final String username;
  final String? imageUrl;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.imageUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final image = (json['profile_picture'] ?? json['image'])?.toString();

    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      imageUrl: (image == null || image.isEmpty) ? null : image,
    );
  }
}