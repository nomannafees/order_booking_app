import 'dart:io';
import '../models/user_model.dart';

class ProfileService {
  // TODO: replace with the real API call, for example:
  // final body = await ApiClient().get('${ApiConstants.baseUrl}/api/profile');
  // return UserModel.fromJson(body['data']);
  Future<UserModel> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const UserModel(name: 'John Doe', username: 'johndoe');
  }

  // TODO: replace with the real upload (multipart request) when the API is ready.
  // Throw an ApiException if the server rejects the image.
  Future<void> uploadAvatar(File image) async {
    await Future.delayed(const Duration(seconds: 2));
  }
}