import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/gradient_button.dart';

class ThankYouScreen extends StatelessWidget {
  final String customerName;

  const ThankYouScreen({super.key, required this.customerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 64),
              ),
              const SizedBox(height: 32),
              const Text(
                'Thank You!',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                'Order for $customerName has been saved successfully.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, color: AppColors.textGrey),
              ),
              const SizedBox(height: 40),
              GradientButton(
                text: 'Back to Home',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}