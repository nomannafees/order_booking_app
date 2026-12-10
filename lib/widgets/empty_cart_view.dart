import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'gradient_button.dart';

class EmptyCartView extends StatefulWidget {
  final VoidCallback onContinue;

  const EmptyCartView({super.key, required this.onContinue});

  @override
  State<EmptyCartView> createState() => _EmptyCartViewState();
}

class _EmptyCartViewState extends State<EmptyCartView>
    with SingleTickerProviderStateMixin {
  // Moves the illustration up and down slowly
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Widget _dot(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _illustration() {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft circles
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),

          // Green circle with the cart
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 52,
              color: Colors.white,
            ),
          ),

          // Small decorative dots
          Positioned(top: 22, right: 38, child: _dot(14, 0.45)),
          Positioned(bottom: 34, left: 28, child: _dot(10, 0.35)),
          Positioned(top: 62, left: 16, child: _dot(8, 0.5)),
          Positioned(bottom: 52, right: 18, child: _dot(6, 0.4)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: TweenAnimationBuilder<double>(
          // Fades in and slides up when the screen opens
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 24 * (1 - value)),
              child: child,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _float,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, -10 * _float.value),
                  child: child,
                ),
                child: _illustration(),
              ),
              const SizedBox(height: 28),
              const Text(
                'Your cart is empty',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              const Text(
                "Looks like you haven't added anything yet.\n"
                    'Browse the categories and pick some products.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 240,
                child: GradientButton(
                  text: 'Continue Shopping',
                  onPressed: widget.onContinue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}