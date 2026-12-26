import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    (
    '1. Introduction',
    'Hexalogicx Order Booker ("the app") helps businesses manage customers, products, orders and payments. This policy explains what information the app uses and how it is protected.',
    ),
    (
    '2. Information we collect',
    'Account information: your name, username, email address and profile photo.\n\n'
        'Business data: customers, products, orders, payments and ledger entries that you or your business enter or view in the app.\n\n'
        'Login details: after you log in, a secure session token is stored on your phone so that you stay logged in.',
    ),
    (
    '3. How we use your information',
    'We use your information to log you in, show your business data, place orders, record payments, and let you update your profile. We do not use it for advertising.',
    ),
    (
    '4. Camera and photos',
    'The app asks for access to your camera or gallery only when you choose to set or change your profile photo. The photo you select is uploaded to your account.',
    ),
    (
    '5. Data storage and security',
    'Your data is sent to our servers over a secure (HTTPS) connection. The session token is kept in your phone\'s secure storage. Access to business data is limited to authorized users of that business.',
    ),
    (
    '6. Sharing of information',
    'We do not sell your personal information. Data is shared only with the people of your own business who are allowed to see it, or when required by law.',
    ),
    (
    '7. Data retention',
    'Business records are kept for as long as the business account is active, or as required for accounting and legal reasons. You can ask us to correct or remove your personal information.',
    ),
    (
    '8. Your choices',
    'You can update your profile photo in Settings, log out at any time, and contact us to ask about, correct or delete your personal information.',
    ),
    (
    '9. Changes to this policy',
    'We may update this policy from time to time. The latest version will always be available in the app.',
    ),
    (
    '10. Contact us',
    'Hexalogicx, Lodhran, Pakistan\nEmail: info@hexalogicx.com\nPhone: 03433252502',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.privacy_tip_outlined,
                    color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Your privacy matters',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Last updated: December 2026',
              style: TextStyle(fontSize: 13, color: muted)),
          const SizedBox(height: 12),
          for (final section in _sections)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    section.$2,
                    style: TextStyle(fontSize: 15, height: 1.55, color: muted),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}