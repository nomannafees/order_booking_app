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
import '../../widgets/stock_check.dart';
import '../../core/network/api_exception.dart';
import '../../services/order_service.dart';
import '../../core/storage/token_storage.dart';
import '../../widgets/booker_picker_sheet.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // true only when the logged-in user is the owner
  bool _isOwner = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await TokenStorage.readRole();
    if (!mounted) return;
    setState(() => _isOwner = role == 'owner');
  }

  // Same bottom sheet as the product list
  Future<void> _editQuantity(BuildContext context, CartItem item) async {
    final newQuantity = await showQuantitySheet(
      context,
      title: item.product.name,
      current: item.quantity,
    );
    if (newQuantity == null || !context.mounted) return;

    // Do not allow more than the stock
    final allowed = await checkStock(context, item.product, newQuantity);
    if (allowed != null) cartController.add(item.product, allowed);
  }

  // Opens the customer list and stores the choice
  Future<void> _pickCustomer(BuildContext context) async {
    final customer = await showCustomerPicker(context);
    if (customer != null) cartController.setCustomer(customer);
  }

  // Opens the booker list (owner only) and stores the choice
  Future<void> _pickBooker(BuildContext context) async {
    final booker = await showBookerPicker(context);
    if (booker != null) cartController.setBooker(booker);
  }

  Future<void> _finalBill(BuildContext context) async {
    // An order needs a customer: ask for one if none is selected
    if (cartController.customer == null) {
      await _pickCustomer(context);
      if (!context.mounted || cartController.customer == null) return;
    }
    // The owner must also choose the booker. An order is always made by a booker.
    if (_isOwner && cartController.booker == null) {
      await _pickBooker(context);
      if (!context.mounted || cartController.booker == null) return;
    }

    final customer = cartController.customer!;
    final count = cartController.count;
    final total = cartController.totalPrice.toStringAsFixed(2);

    final confirmed = await showConfirmDialog(
      context,
      title: 'Generate final bill?',
      message: 'Customer: ${customer.name}\n'
          '${_isOwner ? 'Booker: ${cartController.booker!.name}\n' : ''}'
          '$count product${count == 1 ? '' : 's'}\nTotal: $total',
      confirmText: 'Final Bill',
      icon: Icons.receipt_long,
    );
    if (!confirmed || !context.mounted) return;

    final order = OrderModel(
      customer: customer,
      items: cartController.items,
      total: cartController.totalPrice,
      createdAt: DateTime.now(),
    );

    // Loading circle that blocks taps while the order is being sent
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );

    try {
      final bookerId = _isOwner ? cartController.booker!.id : await TokenStorage.readBookerID();
      if (bookerId == null || bookerId.isEmpty) {
        throw const ApiException(
          'Booker ID not found. Please login again.',
        );
      }
      await OrderService().placeOrder(
        order,
        bookerId: bookerId,
      );
    } on ApiException catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context); // close the loading circle
      _showError(
        context,
        e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message,
      );
      return; // the cart stays as it is, so the user can try again
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      _showError(context, 'Could not send the order. Please try again.');
      return;
    }

    if (!context.mounted) return;
    Navigator.pop(context); // close the loading circle

    // Saved on the server, so keep it in the app's list as well
    orderController.add(order);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ThankYouScreen(customerName: customer.name),
      ),
          (route) => route.isFirst,
    );
    cartController.clear();
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.error),
      );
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
    final count = cartController.count;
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Row(
            children: [
              // Total on the left
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total • $count product${count == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cartController.totalPrice.toStringAsFixed(2),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),

              // The button fills the rest of the row
              Expanded(
                child: _FinalBillButton(onTap: () => _finalBill(context)),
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
        final booker = cartController.booker;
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
                // Owner only: who the order is made for
                if (_isOwner)
                  Text(
                    booker == null ? 'No booker selected' : 'Booker: ${booker.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: booker == null ? AppColors.error : AppColors.primaryDark,
                    ),
                  ),
              ],
            ),
            actions: [
              // Profile icon: choose or change the customer
              // Owner only: choose or change the booker
              if (_isOwner)
                IconButton(
                  tooltip: 'Select booker',
                  icon: Icon(
                    booker == null ? Icons.badge_outlined : Icons.badge,
                    color: booker == null ? null : AppColors.primary,
                  ),
                  onPressed: () => _pickBooker(context),
                ),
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

class _FinalBillButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FinalBillButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Final Bill',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}