import 'package:flutter/material.dart';

import '../core/cart/cart_controller.dart';
import '../core/constants/app_colors.dart';
import '../models/product_model.dart';
import 'app_network_image.dart';
import 'quantity_sheet.dart';
import 'stock_check.dart';

class ProductTile extends StatefulWidget {
  final ProductModel product;
  final void Function(int quantity) onAddToCart;

  const ProductTile({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  // Checks the stock, then adds to the cart with the allowed quantity
  Future<void> _addToCart(int quantity) async {
    final allowed = await checkStock(context, widget.product, quantity);
    if (allowed == null || !mounted) return; // cancelled or out of stock

    widget.onAddToCart(allowed); // the tile updates itself from the cart
  }

  Future<void> _editQuantity(int current) async {
    final newQuantity = await showQuantitySheet(
      context,
      title: widget.product.name,
      current: current,
    );
    if (newQuantity == null || !mounted) return;

    await _addToCart(newQuantity); // updates the cart automatically
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Product image on the left
          AppNetworkImage(
            url: product.imageUrl,
            size: 56,
            icon: Icons.image,
          ),

          const SizedBox(width: 12),

          // Everything else on the right
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product name gets full available width
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                // Packing and stock
                Wrap(
                  spacing: 10,
                  runSpacing: 3,
                  children: [
                    Text(
                      'Packing: ${product.unitInPacking}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                    if (product.inStock != null)
                      Text(
                        'Stock: ${product.inStock}',
                        style: TextStyle(
                          fontSize: 12,
                          color: product.inStock! > 0
                              ? AppColors.textGrey
                              : AppColors.error,
                        ),
                      ),
                  ],
                ),

                // Price on the left, cart controls on the right
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Price: ',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                              ),
                            ),
                            TextSpan(
                              text: product.salePrice,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Cart icon only. After adding: quantity box and a tick
                    ListenableBuilder(
                      listenable: cartController,
                      builder: (context, _) {
                        final inCart = cartController.quantityOf(product.id);
                        final added = inCart > 0;

                        return Transform.translate(
                          offset: const Offset(0, -10),
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 200),
                            alignment: Alignment.centerRight,
                            child: Row(
                              children: [
                                if (added) ...[
                                  _QuantityBox(
                                    quantity: inCart,
                                    onTap: () => _editQuantity(inCart),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                _CartButton(
                                  added: added,
                                  onTap: added
                                      ? () => cartController.remove(product.id)
                                      : () => _addToCart(1),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The box showing the quantity, with a small edit icon
class _QuantityBox extends StatelessWidget {
  final int quantity;
  final VoidCallback onTap;

  const _QuantityBox({required this.quantity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minWidth: 46),
        height: 39,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$quantity',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

// Round button: cart icon, then a green tick once the product is in the cart
class _CartButton extends StatelessWidget {
  final bool added;
  final VoidCallback? onTap;

  const _CartButton({required this.added, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: added
            ? AppColors.primary
            : AppColors.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              added ? Icons.check_rounded : Icons.add_shopping_cart,
              key: ValueKey(added),
              color: added ? Colors.white : AppColors.primary,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}