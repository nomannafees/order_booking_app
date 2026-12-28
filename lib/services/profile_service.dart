import 'dart:io';
import '../models/user_model.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/storage/user_storage.dart';

class ProfileService {
  // Fast: the user saved at login (no internet needed)
  Future<UserModel?> getCachedProfile() => UserStorage.read();

  // From the server. It also refreshes the saved copy.
  Future<UserModel> getProfile() async {
    final body = await ApiClient().get(ApiConstants.user);

    // Some APIs wrap the user inside "data" or "user"
    final data = body['data'] ?? body['user'] ?? body;
    final fresh = Map<String, dynamic>.from(data as Map);

    // Merge with the saved copy, so fields only the login sends are kept
    final old = await UserStorage.read();
    final merged = {...?old?.raw, ...fresh};

    await UserStorage.save(merged);
    return UserModel.fromJson(merged);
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