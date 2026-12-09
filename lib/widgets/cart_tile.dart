import 'package:flutter/material.dart';
import '../core/cart/cart_controller.dart';
import '../core/constants/app_colors.dart';
import 'app_network_image.dart';

class CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onEditQuantity;
  final VoidCallback onRemove;

  const CartTile({
    super.key,
    required this.item,
    required this.onEditQuantity,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final product = item.product;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          AppNetworkImage(
            url: product.imageUrl,
            size: 56,
            icon: Icons.inventory_2_outlined,
          ),
          const SizedBox(width: 12),

          // Name, then quantity and total price
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _QtyChip(quantity: item.quantity, onTap: onEditQuantity),
                    Text(
                      'Total: ${item.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          _RemoveButton(onTap: onRemove),
        ],
      ),
    );
  }
}

// Small box showing the quantity (tap to edit)
class _QtyChip extends StatelessWidget {
  final int quantity;
  final VoidCallback onTap;

  const _QtyChip({required this.quantity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Qty: $quantity',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

// Round red delete button
class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;

  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const Icon(Icons.delete_outline, color: AppColors.error),
        ),
      ),
    );
  }
}