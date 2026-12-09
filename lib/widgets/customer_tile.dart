import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/customer_model.dart';

class CustomerTile extends StatelessWidget {
  final CustomerModel customer;

  const CustomerTile({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _CodeAvatar(code: customer.code),
          const SizedBox(width: 12),

          // Name, phone, area and address
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 14,
                  runSpacing: 2,
                  children: [
                    if (customer.phone.isNotEmpty)
                      _InfoText(icon: Icons.phone_outlined, text: customer.phone),
                    if (customer.area.isNotEmpty)
                      _InfoText(icon: Icons.map_outlined, text: customer.area),
                  ],
                ),
                if (customer.address.isNotEmpty) ...[
                  const SizedBox(height: 2),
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

          // Opening balance on the right
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Balance',
                style: TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 2),
              Text(
                customer.openingBalance,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ],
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
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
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