import 'dart:io';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final File? localImage; // image just picked from the phone
  final String? networkUrl; // image coming from the API
  final bool isUploading;
  final VoidCallback onEditTap;

  const ProfileAvatar({
    super.key,
    this.localImage,
    this.networkUrl,
    this.isUploading = false,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (localImage != null) {
      image = FileImage(localImage!);
    } else if (networkUrl != null) {
      image = NetworkImage(networkUrl!);
    }

    return Stack(
      children: [
        CircleAvatar(
          radius: 56,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          backgroundImage: image,
          child: image == null
              ? const Icon(Icons.person, size: 56, color: AppColors.primary)
              : null,
        ),

        // Dark overlay with a loader while uploading
        if (isUploading)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black45,
              ),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),

        // Camera button
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: isUploading ? null : onEditTap,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 3,
                ),
              ),
              child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}