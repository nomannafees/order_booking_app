import 'dart:io';
import '../models/user_model.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
class ProfileService {
  Future<UserModel> getProfile() async {
    final body = await ApiClient().get(ApiConstants.user);

    // Some APIs wrap the user inside "data" or "user"
    final data = body['data'] ?? body['user'] ?? body;
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  // TODO: replace with the real upload (multipart request) when the API is ready.
  // Throw an ApiException if the server rejects the image.
  Future<void> uploadAvatar(File image) async {
    await ApiClient().postFile(
      ApiConstants.updateProfilePicture,
      fieldName: 'profile_picture', // must match the backend field name
      file: image,
    );
  }
}