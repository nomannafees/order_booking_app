import 'package:flutter/material.dart';
import 'empty_state_view.dart';

class EmptyCartView extends StatelessWidget {
  final VoidCallback onContinue;

  const EmptyCartView({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.shopping_cart_outlined,
      title: 'Your cart is empty',
      message: "Looks like you haven't added anything yet.\n"
          'Browse the categories and pick some products.',
      buttonText: 'Continue Ordering',
      onButton: onContinue,
    );
  }
}