import 'package:flutter/material.dart';
import '../models/product_model.dart';
import 'confirm_dialog.dart';

Future<int?> checkStock(
    BuildContext context,
    ProductModel product,
    int quantity,
    ) async {
  final stock = product.inStock;

  // The API did not send the stock: nothing to check
  if (stock == null) return quantity;

  // Nothing available
  if (stock <= 0) {
    await showConfirmDialog(
      context,
      title: 'Out of stock',
      message: '"${product.name}" is out of stock and cannot be added to the cart.',
      confirmText: 'OK',
      icon: Icons.remove_shopping_cart_outlined,
      isDanger: true,
      showCancel: false,
    );
    return null;
  }

  if (quantity <= stock) return quantity;

  // More than available: only the in-stock amount can be added
  final accept = await showConfirmDialog(
    context,
    title: 'Not enough stock',
    message: 'Only $stock in stock for "${product.name}".\n'
        'You can add up to $stock only.',
    confirmText: 'Add $stock',
    icon: Icons.inventory_2_outlined,
  );

  return accept ? stock : null;
}