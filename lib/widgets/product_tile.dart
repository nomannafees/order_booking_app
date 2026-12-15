import 'package:flutter/material.dart';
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
  int _quantity = 1; // default quantity

  // Checks the stock, then adds to the cart with the allowed quantity
  Future<void> _addToCart(int quantity) async {
    final allowed = await checkStock(context, widget.product, quantity);
    if (allowed == null || !mounted) return; // cancelled or out of stock

    setState(() => _quantity = allowed); // shows the corrected quantity
    widget.onAddToCart(allowed);
  }

  Future<void> _editQuantity() async {
    final newQuantity = await showQuantitySheet(
      context,
      title: widget.product.name,
      current: _quantity,
    );
    if (newQuantity == null || !mounted) return;

    await _addToCart(newQuantity); // Update adds to the cart automatically
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Product image
          AppNetworkImage(
            url: product.imageUrl,
            size: 56,
            icon: Icons.inventory_2_outlined,
          ),
          const SizedBox(width: 12),

          // Name, then packing and price on one line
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
                  runSpacing: 2,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Packing: ${product.unitInPacking}, ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (product.inStock != null)
                          Text(
                            product.inStock! > 0 ? 'Stock:${product.inStock}' : 'Stock:0',
                            style: TextStyle(
                              fontSize: 12,
                              // fontWeight: FontWeight.w600,
                              color: product.inStock! > 0 ? AppColors.textGrey : AppColors.error,
                            ),
                          ),
                      ],
                    ),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Price: ',
                            style: TextStyle(
                              fontSize: 12,
                              // fontWeight: FontWeight.w600,
                              color: AppColors.textGrey,
                            ),
                          ),
                          TextSpan(
                            text: '${product.salePrice}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Quantity box (tap to change)
          _QuantityBox(quantity: _quantity, onTap: _editQuantity),
          const SizedBox(width: 8),

          // Add to cart button
          _CartButton(onTap: () => _addToCart(_quantity)),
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
        height: 35,
        padding: const EdgeInsets.symmetric(horizontal: 0),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          // border: Border.all(color: AppColors.primary, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

// Round green button with the cart icon
class _CartButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CartButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        boxShadow: [
          // BoxShadow(
          //   color: AppColors.primary.withValues(alpha: 0.3),
          //   blurRadius: 8,
          //   // offset: const Offset(0, 3),
          // ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: const Icon(
            Icons.add_shopping_cart,
            color: AppColors.primary,
            size: 22,
          ),
        ),
      ),
    );
  }
}