import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _phone = '03433252502';
  static const _whatsapp = '923433252502'; // international format, no + or 0
  static const _email = 'info@hexalogicx.com';
  static const _whatsappGreen = Color(0xFF25D366);

  static const _faqs = [
    (
    'How do I place an order?',
    'Open Categories, choose the products and add them to the cart. Then open the cart, select the customer and confirm the order.',
    ),
    (
    'How do I receive a payment?',
    'Open the customer, tap Debit / Credit, then tap Add Payment. Enter the amount, check the details and confirm. Owners must choose a booker first.',
    ),
    (
    'How do I change my profile photo?',
    'Open Settings and tap the camera button on your photo. You can take a new photo or choose one from your gallery.',
    ),
    (
    'The data is not loading. What should I do?',
    'Check your internet connection and pull the screen down to refresh. If the problem stays, log out, log in again or contact support.',
    ),
    (
    'I forgot my password.',
    'Please contact your administrator or our support team using the buttons above, and we will help you reset it.',
    ),
    (
    'Why does a product have no picture?',
    'Pictures are added by the business owner. If a product has none, a placeholder icon is shown.',
    ),
    (
    'How do I log out?',
    'Open the menu (three dots) at the top of the dashboard and choose Logout.',
    ),
  ];

  Future<void> _open(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link.')),
      );
    }
  }

  Widget _contactCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.30)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'How can we help you?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Find quick answers below or talk to our team.',
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),

          // Contact
          _contactCard(
            context,
            icon: Icons.phone_outlined,
            title: 'Call us',
            subtitle: _phone,
            color: AppColors.primary,
            onTap: () => _open(context, Uri.parse('tel:$_phone')),
          ),
          _contactCard(
            context,
            icon: Icons.chat_outlined,
            title: 'WhatsApp',
            subtitle: 'Chat with our support team',
            color: _whatsappGreen,
            onTap: () => _open(context, Uri.parse('https://wa.me/$_whatsapp')),
          ),
          _contactCard(
            context,
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: _email,
            color: const Color(0xFF3B82F6),
            onTap: () => _open(
              context,
              Uri(
                scheme: 'mailto',
                path: _email,
                query: 'subject=Order Booker App Support',
              ),
            ),
          ),

          // Questions
          const Padding(
            padding: EdgeInsets.only(top: 18, bottom: 8),
            child: Text(
              'Frequently asked questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          for (final faq in _faqs)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              color: AppColors.primary.withValues(alpha: 0.06),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Theme(
                // removes the default lines of ExpansionTile
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Text(
                    faq.$1,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  children: [
                    Text(
                      faq.$2,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}