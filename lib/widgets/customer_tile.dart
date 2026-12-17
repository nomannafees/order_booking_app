import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_colors.dart';
import '../models/customer_model.dart';

class CustomerTile extends StatelessWidget {
  final CustomerModel customer;

  final VoidCallback? onTap;
  final VoidCallback? onBalanceTap; // opens the customer detail page

  const CustomerTile({
    super.key,
    required this.customer,
    this.onTap,
    this.onBalanceTap,
  });

  // Opens the phone dialer with the number already typed in
  Future<void> _callNumber(BuildContext context) async {
    // Keep only digits and +
    final number = customer.phone.replaceAll(RegExp(r'[^0-9+]'), '');

    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {}

    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone dialer')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            _CodeAvatar(code: customer.code),
            const SizedBox(width: 12),
      
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Name
                  Text(
                    customer.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
      
                  // 2. Phone and area on one line
                  if (customer.phone.isNotEmpty || customer.area.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (customer.phone.isNotEmpty)
                          _PhoneLink(
                            phone: customer.phone,
                            onTap: () => _callNumber(context),
                          ),
                        if (customer.phone.isNotEmpty && customer.area.isNotEmpty)
                          const SizedBox(width: 6),
                        if (customer.area.isNotEmpty)
                          Flexible(
                            child: _InfoText(
                              icon: Icons.map_outlined,
                              text: customer.area,
                            ),
                          ),
                      ],
                    ),
                  ],
      
                  // 3. Address on the second line
                  if (customer.address.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _InfoText(
                      icon: Icons.location_on_outlined,
                      text: customer.address,
                      maxLines: 2,
                    ),
                  ],
                ],
      
              ),
            ),
            const SizedBox(width: 8),

            // Opening balance on the right: tap it to open the customer details
            Material(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onBalanceTap,
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Balance',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            customer.openingBalance,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      if (onBalanceTap != null) ...[
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Round avatar showing the customer code
class _CodeAvatar extends StatelessWidget {
  final String code;

  const _CodeAvatar({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown, // shrinks long codes to fit
        child: Text(
          code.isEmpty ? '#' : code,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}

// Small grey line with an icon in front
class _InfoText extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const _InfoText({
    required this.icon,
    required this.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 14, color: AppColors.textGrey),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
        ),
      ],
    );
  }
}

// Phone number with a green circle icon, opens the dialer when tapped
class _PhoneLink extends StatelessWidget {
  final String phone;
  final VoidCallback onTap;

  const _PhoneLink({required this.phone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3), // bigger tap area
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Green circle behind the icon
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(45), // Background opacity
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone,
                size: 14,
                color: AppColors.primary, // Fully opaque icon
              ),
            ),
            const SizedBox(width: 6),
            Text(
              phone,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}