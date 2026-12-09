import 'package:flutter/material.dart';
import '../../core/cart/cart_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/cart_tile.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/quantity_sheet.dart';
import 'thank_you_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // Same bottom sheet as the product list
  Future<void> _editQuantity(BuildContext context, CartItem item) async {
    final newQuantity = await showQuantitySheet(
      context,
      title: item.product.name,
      current: item.quantity,
    );

    if (newQuantity != null) {
      cartController.add(item.product, newQuantity); // updates the quantity
    }
  }

  void _finalBill(BuildContext context) {
    // Keep only the first screen (Home) and show Thank You on top of it
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ThankYouScreen()),
          (route) => route.isFirst,
    );
    cartController.clear();
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: AppColors.primaryDark, width: 2)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: GradientButton(
                  width: 100,
                  text: 'Confirm ',
                  onPressed: () => _finalBill(context),
                ),
              ),
              const SizedBox(width: 16),

              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 14, color: AppColors.textGrey),
                  ),
                  Text(
                    cartController.totalPrice.toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds whenever the cart changes
    return ListenableBuilder(
      listenable: cartController,
      builder: (context, _) {
        final items = cartController.items;

        return Scaffold(
          appBar: AppBar(title: const Text('Cart')),
          body: items.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            separatorBuilder: (_, __) =>
            const Divider(height: 1, indent: 84),
            itemBuilder: (_, index) {
              final item = items[index];
              return CartTile(
                key: ValueKey(item.product.id),
                item: item,
                onEditQuantity: () => _editQuantity(context, item),
                onRemove: () => cartController.remove(item.product.id),
              );
            },
          ),
          bottomNavigationBar: items.isEmpty ? null : _buildBottomBar(context),
        );
      },
    );
  }
}