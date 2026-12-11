import 'package:flutter/material.dart';
import '../../core/cart/cart_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../views/cart/cart_screen.dart';

class QuickActions extends StatelessWidget {
  final void Function(int tabIndex) onOpenTab; // switches the Home tab

  const QuickActions({super.key, required this.onOpenTab});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          icon: Icons.add_shopping_cart,
          label: 'New Order',
          color: AppColors.primary,
          onTap: () => onOpenTab(3), // Customers: pick who the order is for
        ),
        _ActionButton(
          icon: Icons.category_outlined,
          label: 'Categories',
          color: const Color(0xFFF59E0B),
          onTap: () => onOpenTab(1),
        ),
        _ActionButton(
          icon: Icons.inventory_2_outlined,
          label: 'Products',
          color: const Color(0xFF3B82F6),
          onTap: () => onOpenTab(2),
        ),
        // The cart button updates its badge by itself
        ListenableBuilder(
          listenable: cartController,
          builder: (context, _) => _ActionButton(
            icon: Icons.shopping_cart_outlined,
            label: 'Cart',
            color: const Color(0xFF8B5CF6),
            badge: cartController.count,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final int badge;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Badge(
                isLabelVisible: badge > 0,
                label: Text('$badge'),
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center, // keeps the icon centered
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}