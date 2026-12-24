import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/dashboard_model.dart';
import '../../views/orders/order_detail_screen.dart';
import '../../views/orders/orders_screen.dart';
import '../order_tile.dart';

class RecentOrdersSection extends StatelessWidget {
  final List<RecentOrder> orders;

  const RecentOrdersSection({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Recent orders',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OrdersScreen()),
                );
              },
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (orders.isEmpty)
          const _EmptyOrders()
        else
          Container(
            clipBehavior: Clip.antiAlias, // keeps the tap ripple inside the corners
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              // border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              children: [
                for (var i = 0; i < orders.length; i++) ...[
                  OrderTile(
                    order: orders[i],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(
                            orderId: orders[i].id,
                            invoiceNo: orders[i].invoiceNo,
                          ),
                        ),
                      );
                    },
                  ),
                  if (i != orders.length - 1) const Divider(height: 1, indent: 72),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        // border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 40, color: AppColors.textGrey),
          SizedBox(height: 12),
          Text('No orders yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('Orders you place will show up here.', style: TextStyle(color: AppColors.textGrey)),
        ],
      ),
    );
  }
}