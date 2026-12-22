import 'package:flutter/material.dart';
import 'app_shimmer.dart';

// ---------------- Categories: grid of tiles ----------------
class CategoryGridShimmer extends StatelessWidget {
  const CategoryGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 8,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShimmerBox(width: 72, height: 72, radius: 16),
              SizedBox(height: 14),
              ShimmerBox(width: 90, height: 14),
              SizedBox(height: 8),
              ShimmerBox(width: 56, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Products: list rows ----------------
class ProductListShimmer extends StatelessWidget {
  const ProductListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: 10,
        itemBuilder: (_, __) => const _ProductRowSkeleton(),
      ),
    );
  }
}

// Bottom of the products list while the next page loads
class ProductMoreShimmer extends StatelessWidget {
  const ProductMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        children: [
          _ProductRowSkeleton(),
          _ProductRowSkeleton(),
        ],
      ),
    );
  }
}

class _ProductRowSkeleton extends StatelessWidget {
  const _ProductRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ShimmerBox(width: 56, height: 56, radius: 12), // image
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 150, height: 18), // name
                SizedBox(height: 10),
                ShimmerBox(width: 110, height: 12), // packing and price
              ],
            ),
          ),
          SizedBox(width: 8),
          ShimmerBox(width: 56, height: 40, radius: 12), // quantity box
          SizedBox(width: 8),
          ShimmerBox(height: 44, isCircle: true), // cart button
        ],
      ),
    );
  }
}

// ---------------- Customers: list rows ----------------
class CustomerRowSkeleton extends StatelessWidget {
  const CustomerRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ShimmerBox(height: 56, isCircle: true), // code avatar
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 160, height: 18), // name
                SizedBox(height: 8),
                Row(
                  children: [
                    ShimmerBox(width: 90, height: 12), // phone
                    SizedBox(width: 12),
                    ShimmerBox(width: 60, height: 12), // area
                  ],
                ),
                SizedBox(height: 8),
                ShimmerBox(width: 180, height: 12), // address
              ],
            ),
          ),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerBox(width: 44, height: 10), // "Balance"
              SizedBox(height: 8),
              ShimmerBox(width: 56, height: 16), // amount
            ],
          ),
        ],
      ),
    );
  }
}

// Whole screen while the first page loads
class CustomerListShimmer extends StatelessWidget {
  const CustomerListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: 10,
        itemBuilder: (_, __) => const CustomerRowSkeleton(),
      ),
    );
  }
}

// Bottom of the list while the next page loads
class CustomerMoreShimmer extends StatelessWidget {
  const CustomerMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        children: [
          CustomerRowSkeleton(),
          CustomerRowSkeleton(),
        ],
      ),
    );
  }
}

// ---------------- Settings: profile and options ----------------
class SettingsShimmer extends StatelessWidget {
  const SettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 24),
            const ShimmerBox(height: 112, isCircle: true), // photo
            const SizedBox(height: 16),
            const ShimmerBox(width: 170, height: 22), // name
            const SizedBox(height: 8),
            const ShimmerBox(width: 110, height: 14), // username
            const SizedBox(height: 32),
            const Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: 20),
                child: ShimmerBox(width: 70, height: 12), // section title
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < 6; i++) const _SettingsRowSkeleton(),
          ],
        ),
      ),
    );
  }
}

class _SettingsRowSkeleton extends StatelessWidget {
  const _SettingsRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          ShimmerBox(width: 40, height: 40, radius: 12), // icon
          SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ShimmerBox(width: 140, height: 16), // title
            ),
          ),
          ShimmerBox(width: 14, height: 14), // arrow
        ],
      ),
    );
  }
}

// ---------------- Orders: list rows ----------------
class OrderRowSkeleton extends StatelessWidget {
  const OrderRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ShimmerBox(height: 44, isCircle: true),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 150, height: 16),
                SizedBox(height: 8),
                ShimmerBox(width: 120, height: 12),
              ],
            ),
          ),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShimmerBox(width: 60, height: 16),
              SizedBox(height: 6),
              ShimmerBox(width: 44, height: 14, radius: 8),
            ],
          ),
        ],
      ),
    );
  }
}

class OrderListShimmer extends StatelessWidget {
  const OrderListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: 10,
        itemBuilder: (_, __) => const OrderRowSkeleton(),
      ),
    );
  }
}

class OrderMoreShimmer extends StatelessWidget {
  const OrderMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(children: [OrderRowSkeleton(), OrderRowSkeleton()]),
    );
  }
}

// ---------------- Order detail ----------------
class OrderDetailShimmer extends StatelessWidget {
  const OrderDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: double.infinity, height: 140, radius: 20),
            SizedBox(height: 16),
            ShimmerBox(width: double.infinity, height: 96, radius: 20),
            SizedBox(height: 24),
            ShimmerBox(width: 120, height: 18),
            SizedBox(height: 12),
            ShimmerBox(width: double.infinity, height: 220, radius: 20),
            SizedBox(height: 16),
            ShimmerBox(width: double.infinity, height: 110, radius: 20),
          ],
        ),
      ),
    );
  }
}

// ---------------- Ledger: debit / credit rows ----------------
class LedgerRowSkeleton extends StatelessWidget {
  const LedgerRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ShimmerBox(height: 78, radius: 16),
    );
  }
}

// Whole list while the first page loads
class LedgerListShimmer extends StatelessWidget {
  const LedgerListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder: (_, __) => const LedgerRowSkeleton(),
      ),
    );
  }
}

// Bottom of the list while the next page loads
class LedgerMoreShimmer extends StatelessWidget {
  const LedgerMoreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        children: [
          LedgerRowSkeleton(),
          LedgerRowSkeleton(),
        ],
      ),
    );
  }
}