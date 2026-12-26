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
// Same layout as the real order detail page
class OrderDetailShimmer extends StatelessWidget {
  const OrderDetailShimmer({super.key});

  // Card with the same padding and radius as the real cards.
  // The 1.5 border is subtracted from the padding so the size matches.
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: child,
    );
  }

  // Icon and text line, like _infoRow
  Widget _infoRow(double textWidth) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const ShimmerBox(width: 18, height: 18, radius: 4),
          const SizedBox(width: 10),
          _TextLine(width: textWidth, bar: 12, line: 18),
        ],
      ),
    );
  }

  // Name and price on the left, amount on the right, like _itemRow
  Widget _itemRow() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TextLine(width: 170, bar: 14, line: 19),
                _TextLine(width: 90, bar: 11, line: 17),
              ],
            ),
          ),
          SizedBox(width: 12),
          _TextLine(width: 60, bar: 14, line: 19),
        ],
      ),
    );
  }

  Widget _amountRow(double fontLine, double labelWidth, double valueWidth) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _TextLine(width: labelWidth, bar: 14, line: fontLine),
          _TextLine(width: valueWidth, bar: 14, line: fontLine),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer card: image, name, code, date and time, phone, address
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      ShimmerBox(width: 56, height: 56, radius: 12),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TextLine(width: 180, bar: 16, line: 22),
                            _TextLine(width: 100, bar: 11, line: 17),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 28,
                    child: Center(child: ShimmerBox(height: 1, radius: 0)),
                  ),
                  _infoRow(160),
                  _infoRow(120),
                  _infoRow(220),
                ],
              ),
            ),

            // "Items (n)" title
            const Padding(
              padding: EdgeInsets.only(top: 24, bottom: 12),
              child: _TextLine(width: 90, bar: 13, line: 18),
            ),

            // Items card
            _card(
              child: Column(
                children: [
                  _itemRow(),
                  const Divider(height: 1, color: Colors.white),
                  _itemRow(),
                  const Divider(height: 1, color: Colors.white),
                  _itemRow(),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary card
            _card(
              child: Column(
                children: [
                  _amountRow(23, 60, 70),
                  _amountRow(23, 80, 50),
                  const SizedBox(
                    height: 20,
                    child: Center(child: ShimmerBox(height: 1, radius: 0)),
                  ),
                  _amountRow(28, 110, 90),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ---------------- Ledger: debit / credit rows ----------------
// A bar that takes the same height as one line of text
class _TextLine extends StatelessWidget {
  final double width;
  final double bar; // height of the grey bar
  final double line; // height of the real text line
  final bool alignEnd;

  const _TextLine({
    required this.width,
    required this.bar,
    required this.line,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: line,
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: ShimmerBox(width: width, height: bar),
      ),
    );
  }
}

// Same layout as the real ledger card (_EntryTile)
class LedgerRowSkeleton extends StatelessWidget {
  const LedgerRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white), // painted by the shimmer
      ),
      child: Row(
        children: [
          const ShimmerBox(height: 42, isCircle: true),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TextLine(width: 150, bar: 14, line: 18),
                SizedBox(height: 2),
                _TextLine(width: 100, bar: 10, line: 14),
                SizedBox(height: 2),
                _TextLine(width: 120, bar: 10, line: 14),
                SizedBox(height: 6),
                ShimmerBox(width: 54, height: 17, radius: 8),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _TextLine(width: 80, bar: 16, line: 20, alignEnd: true),
              SizedBox(height: 2),
              _TextLine(width: 40, bar: 10, line: 14, alignEnd: true),
              SizedBox(height: 6),
              _TextLine(width: 70, bar: 10, line: 14, alignEnd: true),
            ],
          ),
        ],
      ),
    );
  }
}

// Same layout as the three total boxes at the top of the ledger page
class LedgerTotalsShimmer extends StatelessWidget {
  const LedgerTotalsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: ShimmerBox(height: 76, radius: 16)),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 76, radius: 16)),
              ],
            ),
            SizedBox(height: 12),
            ShimmerBox(width: double.infinity, height: 76, radius: 16),
          ],
        ),
      ),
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