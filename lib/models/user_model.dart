import '../core/constants/api_constants.dart';

class UserModel {
  final String id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String status;
  final String role; // owner, booker or customer
  final String tenantId;
  final String bookerId;
  final String customerId;

  // As the API sends it: "profile_picture/abc.jpg" or a full URL
  final String? profilePicture;

  // The complete object, exactly as the API sent it (this is what we save)
  final Map<String, dynamic> raw;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.status,
    required this.role,
    required this.tenantId,
    required this.bookerId,
    required this.customerId,
    required this.profilePicture,
    required this.raw,
  });

  // Full link to the photo, ready for NetworkImage
  String? get imageUrl => ApiConstants.imageUrl(profilePicture);

  Map<String, dynamic> toJson() => raw;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String text(dynamic value) => value?.toString() ?? '';

    final role = json['role_get'];
    final image = text(json['profile_picture'] ?? json['image']);

    return UserModel(
      id: text(json['id']),
      name: text(json['name']),
      username: text(json['username']),
      email: text(json['email']),
      phone: text(json['phone']),
      status: text(json['status']),
      role: (role is Map ? text(role['name']) : text(role)).toLowerCase(),
      tenantId: text(json['tenant_id']),
      bookerId: text(json['booker_id']),
      customerId: text(json['customer_id']),
      profilePicture: image.isEmpty ? null : image,
      raw: Map<String, dynamic>.from(json),
    );
  }
}