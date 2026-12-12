import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _phone = '03433252502';
  static const _whatsapp = '923033252502'; // international format, no + or 0
  static const _email = 'info@hexalogicx.com';
  static const _website = 'https://hexalogicx.com/';
  static const _location = 'Lodhran, Pakistan';
  static const _whatsappGreen = Color(0xFF25D366);

  static const _whatsappMessage =
      'Hello Hexalogicx, I would like to know more about your services.';

  // What we do
  static const _services = [
    (
    Icons.language,
    'Web & Software Development',
    'Modern, responsive and scalable websites and web applications built for real business needs.',
    ),
    (
    Icons.cloud_outlined,
    'SaaS Products & Solutions',
    'Software-as-a-service platforms that simplify workflows and improve productivity.',
    ),
    (
    Icons.phone_android,
    'Mobile Application Development',
    'Intuitive, user-friendly mobile apps that bring digital services directly to users.',
    ),
    (
    Icons.business_center_outlined,
    'Business Management Systems',
    'Customized ERP and CRM systems that streamline operations and improve decision-making.',
    ),
    (
    Icons.brush_outlined,
    'UI/UX & Digital Experiences',
    'Clean, engaging interfaces that make technology easier and more enjoyable to use.',
    ),
    (
    Icons.sync_alt,
    'Business Integrations & Automation',
    'Connecting business tools and systems to reduce manual work and improve efficiency.',
    ),
  ];

  // Why Hexalogicx
  static const _reasons = [
    (
    Icons.lightbulb_outline,
    'Innovation First',
    'We embrace modern technologies and creative approaches to solve problems.',
    ),
    (
    Icons.verified_outlined,
    'Quality Driven',
    'We deliver reliable, functional and well-designed solutions.',
    ),
    (
    Icons.people_outline,
    'User Focused',
    'Every product is designed with its users and their needs in mind.',
    ),
    (
    Icons.trending_up,
    'Business Oriented',
    'We build solutions that address practical challenges and support growth.',
    ),
    (
    Icons.autorenew,
    'Continuous Improvement',
    'Great technology evolves through learning, innovation and refinement.',
    ),
  ];

  // Opens a link in the matching app (dialer, WhatsApp, mail, browser)
  Future<void> _open(BuildContext context, Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this on your device.')),
      );
    }
  }

  void _call(BuildContext context) =>
      _open(context, Uri(scheme: 'tel', path: _phone));

  void _chat(BuildContext context) => _open(
    context,
    Uri.parse(
      'https://wa.me/$_whatsapp?text=${Uri.encodeComponent(_whatsappMessage)}',
    ),
  );

  void _sendEmail(BuildContext context) =>
      _open(context, Uri(scheme: 'mailto', path: _email));

  void _openWebsite(BuildContext context) =>
      _open(context, Uri.parse(_website));

  // ---------- small building blocks ----------

  Widget _iconBox(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.primary, size: 22),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _paragraph(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          height: 1.55,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _feature(IconData icon, String title, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactTile(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        VoidCallback? onTap,
      }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: _iconBox(icon),
      title: Text(
        label,
        style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    );
  }

  Widget _header() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Icon(Icons.hexagon_outlined, color: Colors.white, size: 52),
          SizedBox(height: 12),
          Text(
            'Hexalogicx',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Building Technology. Creating Possibilities.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // Fixed bar at the bottom with the two contact buttons
  Widget _buildBottomBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _chat(context),
                  icon: const Icon(Icons.chat),
                  label: const Text('WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _whatsappGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _call(context),
                  icon: const Icon(Icons.call),
                  label: const Text('Call'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryDark,
                    side: const BorderSide(color: AppColors.primary),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      bottomNavigationBar: _buildBottomBar(context),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _header(),

          _title('About Hexalogicx'),
          _paragraph(
            'We believe technology should make life easier, businesses smarter, '
                'and ideas more powerful. Hexalogicx is a technology and software '
                'development company dedicated to creating innovative digital '
                'solutions that help businesses grow, operate efficiently, and '
                'succeed in an increasingly connected world.',
          ),
          _paragraph(
            'From modern web applications and mobile apps to intelligent '
                'business management systems and scalable SaaS platforms, we '
                'transform ideas into practical digital products. We don\'t just '
                'build software; we build digital experiences that create '
                'opportunities.',
          ),

          _title('Our Mission'),
          _paragraph(
            'To empower businesses and individuals through innovative, '
                'reliable, and user-focused technology solutions. We aim to '
                'simplify complex challenges, improve business operations, and '
                'make modern technology accessible through thoughtfully '
                'developed digital products.',
          ),

          _title('Our Vision'),
          _paragraph(
            'To become a trusted technology partner recognized for innovation, '
                'quality, and excellence in digital product development. We '
                'envision a future where our solutions help businesses evolve, '
                'people connect, and ideas become impactful digital experiences.',
          ),

          _title('What We Do'),
          for (final s in _services) _feature(s.$1, s.$2, s.$3),

          _title('Why Hexalogicx?'),
          for (final r in _reasons) _feature(r.$1, r.$2, r.$3),

          _title('Our Philosophy'),
          _paragraph(
            'Technology is more than just code. It\'s about solving problems, '
                'creating opportunities, and making everyday experiences better. '
                'Every project represents an opportunity to innovate, every '
                'challenge inspires a solution, and every product reflects our '
                'commitment to quality and progress.',
          ),

          _title('Contact Us'),
          _contactTile(
            context,
            icon: Icons.call_outlined,
            label: 'Phone & WhatsApp',
            value: _phone,
            onTap: () => _call(context),
          ),
          _contactTile(
            context,
            icon: Icons.email_outlined,
            label: 'Email',
            value: _email,
            onTap: () => _sendEmail(context),
          ),
          _contactTile(
            context,
            icon: Icons.public,
            label: 'Website',
            value: 'hexalogicx.com',
            onTap: () => _openWebsite(context),
          ),
          _contactTile(
            context,
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: _location,
          ),

          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Let\'s Build the Future Together.\n'
                  'Hexalogicx — Turning Ideas Into Digital Reality.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}