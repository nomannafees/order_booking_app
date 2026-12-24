import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'gradient_button.dart';

class EmptyStateView extends StatefulWidget {
  final IconData icon;
  final String title;
  final String message;
  final Future<void> Function()? onRefresh; // pull-to-refresh (optional)
  final String? buttonText; // button (optional)
  final VoidCallback? onButton;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onRefresh,
    this.buttonText,
    this.onButton,
  });

  @override
  State<EmptyStateView> createState() => _EmptyStateViewState();
}

class _EmptyStateViewState extends State<EmptyStateView>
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

          // Green circle with the icon of this page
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
            child: Icon(widget.icon, size: 52, color: Colors.white),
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
    final content = Padding(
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
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.textGrey,
              ),
            ),
            if (widget.buttonText != null && widget.onButton != null) ...[
              const SizedBox(height: 32),
              SizedBox(
                width: 240,
                child: GradientButton(
                  text: widget.buttonText!,
                  onPressed: widget.onButton!,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    // Scrollable so that pull-to-refresh works on an empty screen
    final body = LayoutBuilder(
      builder: (_, box) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Center(child: content),
        ),
      ),
    );

    if (widget.onRefresh == null) return body;
    return RefreshIndicator(onRefresh: widget.onRefresh!, child: body);
  }
}