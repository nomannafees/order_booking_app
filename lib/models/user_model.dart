class UserModel {
  final String name;
  final String username;
  final String? imageUrl;

  const UserModel({
    required this.name,
    required this.username,
    this.imageUrl,
  });

  // Used later when the API sends the user as JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final image = (json['profile_picture'] ?? json['image'])?.toString();

    return UserModel(
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      imageUrl: (image == null || image.isEmpty) ? null : image,
    );
  }
}