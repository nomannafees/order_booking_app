import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/theme_controller.dart';
import '../../models/user_model.dart';
import '../../services/profile_service.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/settings_tile.dart';
import '../../widgets/skeletons.dart';
import 'about_screen.dart';
import 'help_support_screen.dart';
import 'privacy_policy_screen.dart';
import '../../core/storage/user_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _profileService = ProfileService();

  UserModel? _user;
  File? _pickedImage;
  bool _isUploading = false;
  bool _notifications = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    // 1. Show the saved information at once
    final cached = await _profileService.getCachedProfile();
    if (!mounted) return;
    if (cached != null) setState(() => _user = cached);

    // 2. Refresh from the server in the background
    try {
      final user = await _profileService.getProfile();
      if (!mounted) return;
      setState(() {
        _user = user;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted || _user != null) return; // the saved copy is already shown
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || _user != null) return;
      setState(() => _error = 'Could not load your profile.');
    }
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() => _error = null); // shows the loader again
                _loadProfile();
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  // Pick an image, show it right away, then upload it
  Future<void> _pickImage(ImageSource source) async {
    XFile? picked;

    // 1. Open the picker. Catch errors so they are not silent
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
      );
    } catch (e) {
      debugPrint('Image picker error: $e');
      _showMessage('Could not open that image. Please try another one.');
      return;
    }

    if (picked == null) {
      debugPrint('Image picker returned nothing (cancelled or failed)');
      return;
    }

    final file = File(picked.path);
    debugPrint('Picked: ${file.path} (${await file.length()} bytes)');

    // 2. Check that Flutter can actually show this image
    if (!mounted) return;
    await FileImage(file).evict(); // clear any old cached copy of this path
    if (!mounted) return;

    var canShow = true;
    await precacheImage(
      FileImage(file),
      context,
      onError: (_, __) => canShow = false,
    );

    if (!canShow) {
      _showMessage('This image type is not supported. Please choose a JPG or PNG.');
      return;
    }
    if (!mounted) return;

    // 3. Show it and upload it
    setState(() {
      _pickedImage = file;
      _isUploading = true;
    });

    try {
      await _profileService.uploadAvatar(file);

      // Refresh the saved user so every screen shows the new photo
      try {
        final user = await _profileService.getProfile();
        if (mounted) setState(() => _user = user);
      } catch (_) {}

      _showMessage('Profile photo updated');
      _showMessage('Profile photo updated');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _pickedImage = null); // upload failed, undo the preview

      // Show the real reason from the backend if there is one
      final reason =
      e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message;
      _showMessage(reason);
    } catch (_) {
      if (!mounted) return;
      setState(() => _pickedImage = null);
      _showMessage('Could not upload the photo. Please try again.');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }



  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = themeNotifier.value == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _error != null
          ? _buildError()
          : _user == null
          ? const SettingsShimmer()
          : ListView(
          
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SizedBox(height: 24),

          // Photo, name and username
          Center(
            child: ProfileAvatar(
              localImage: _pickedImage,
              networkUrl: _user!.imageUrl,
              isUploading: _isUploading,
              onEditTap: _showImageOptions,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _user!.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${_user!.username}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textGrey,
            ),
          ),

          // Account
          _sectionTitle('Account'),
          const SettingsTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            enabled: false, // coming later
          ),
          const SettingsTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            enabled: false,
          ),

          // Preferences
          _sectionTitle('Preferences'),
          SettingsTile(
            icon: Icons.notifications_none,
            title: 'Notifications',
            trailing: Switch(
              value: _notifications,
              activeColor: AppColors.primary,
              onChanged: (value) =>
                  setState(() => _notifications = value),
            ),
          ),
          SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: isDark,
              activeColor: AppColors.primary,
              onChanged: (value) {
                themeNotifier.value =
                value ? ThemeMode.dark : ThemeMode.light;
                setState(() {});
              },
            ),
          ),
          SettingsTile(
            icon: Icons.language,
            title: 'Language',
            enabled: false,
          ),

          // Support
          // Support
          _sectionTitle('Support'),
          SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
            ),
          ),
          SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
          SettingsTile(
            icon: Icons.info_outline,
            title: 'About Us',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
        ],
      ),
    );
  }
}