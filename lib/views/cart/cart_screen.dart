import 'package:flutter/material.dart';
import '../../core/cart/cart_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/cart_tile.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/quantity_sheet.dart';
import 'thank_you_screen.dart';
import '../../widgets/confirm_dialog.dart';
import '../../core/cart/order_controller.dart';
import '../../models/order_model.dart';
import '../../widgets/customer_picker_sheet.dart';
import '../../widgets/empty_cart_view.dart';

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

  // Opens the customer list and stores the choice
  Future<void> _pickCustomer(BuildContext context) async {
    final customer = await showCustomerPicker(context);
    if (customer != null) cartController.setCustomer(customer);
  }

  Future<void> _finalBill(BuildContext context) async {
    // An order needs a customer: ask for one if none is selected
    if (cartController.customer == null) {
      await _pickCustomer(context);
      if (!context.mounted || cartController.customer == null) return;
    }

    final customer = cartController.customer!;
    final count = cartController.count;
    final total = cartController.totalPrice.toStringAsFixed(2);

    final confirmed = await showConfirmDialog(
      context,
      title: 'Generate final bill?',
      message: 'Customer: ${customer.name}\n'
          '$count product${count == 1 ? '' : 's'}\nTotal: $total',
      confirmText: 'Final Bill',
      icon: Icons.receipt_long,
    );
    if (!confirmed || !context.mounted) return;

    // Save the order as a new record for this customer
    final order = OrderModel(
      customer: customer,
      items: cartController.items,
      total: cartController.totalPrice,
      createdAt: DateTime.now(),
    );
    orderController.add(order);
    debugPrint('New order: ${order.toJson()}'); // what we will post to the API later

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ThankYouScreen(customerName: customer.name),
      ),
          (route) => route.isFirst,
    );
    cartController.clear();
  }

  Future<void> _removeItem(BuildContext context, CartItem item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remove item?',
      message: 'Remove "${item.product.name}" from your cart?',
      confirmText: 'Remove',
      icon: Icons.delete_outline,
      isDanger: true,
    );

    if (confirmed) cartController.remove(item.product.id);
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
              GradientButton(
                  width: 150,
                  text: 'Confirm ',
                  onPressed: () => _finalBill(context),
                ),

              const SizedBox(width: 75),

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
        final customer = cartController.customer;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cart'),
                Text(
                  customer?.name ?? 'No customer selected',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: customer == null ? AppColors.error : AppColors.primaryDark,
                  ),
                ),
              ],
            ),
            actions: [
              // Profile icon: choose or change the customer
              IconButton(
                tooltip: 'Select customer',
                icon: Icon(
                  customer == null
                      ? Icons.person_add_alt_1_outlined
                      : Icons.account_circle,
                  color: customer == null ? null : AppColors.primary,
                ),
                onPressed: () => _pickCustomer(context),
              ),
            ],
          ),
          body: items.isEmpty
              ? EmptyCartView(onContinue: () => Navigator.pop(context))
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
                onRemove: () => _removeItem(context, item),
              );
            },
          ),
          bottomNavigationBar: items.isEmpty ? null : _buildBottomBar(context),
        );
      },
    );
  }
}