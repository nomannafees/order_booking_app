import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../models/order_detail_model.dart';
import '../../services/order_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/payment_status_chip.dart';
import '../../widgets/skeletons.dart';
import '../../models/customer_detail_model.dart';
import '../../services/customer_service.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/app_network_image.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final String invoiceNo; // shown in the app bar while loading

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.invoiceNo = '',
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _service = OrderService();

  OrderDetail? _order;
  CustomerDetail? _customer; // used when the order has no customer name
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final order = await _service.getDetail(widget.orderId);

      // The order may carry only the customer id, so ask for the customer
      CustomerDetail? customer;
      if (order.customerName.isEmpty && order.customerId.isNotEmpty) {
        try {
          customer = await CustomerService().getDetail(order.customerId);
        } catch (_) {} // the page still works without it
      }

      if (!mounted) return;
      setState(() {
        _order = order;
        _customer = customer;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load this order.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // A rounded white box used for every section
  Widget _card(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.primary.withValues(alpha: 0.12)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        // border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  // Widget _headerCard(BuildContext context, OrderDetail order) {
  //   return _card(
  //     context,
  //     child: Column(
  //       children: [
  //         Row(
  //           children: [
  //             Container(
  //               width: 48,
  //               height: 48,
  //               decoration: const BoxDecoration(
  //                 gradient: AppColors.primaryGradient,
  //                 shape: BoxShape.circle,
  //               ),
  //               child: const Icon(Icons.receipt_long, color: Colors.white),
  //             ),
  //             const SizedBox(width: 12),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     order.invoiceNo,
  //                     maxLines: 1,
  //                     overflow: TextOverflow.ellipsis,
  //                     style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  //                   ),
  //                   const SizedBox(height: 2),
  //                   Text(
  //                     order.dateText,
  //                     style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             // PaymentStatusChip(status: order.paymentStatus),
  //           ],
  //         ),
  //         const Divider(height: 28),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             const Text(
  //               'Bill Amount',
  //               style: TextStyle(fontSize: 14, color: AppColors.textGrey),
  //             ),
  //             Text(
  //               order.total.toStringAsFixed(2),
  //               style: const TextStyle(
  //                 fontSize: 26,
  //                 fontWeight: FontWeight.w800,
  //                 color: AppColors.primaryDark,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textGrey),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  Widget _customerCard(BuildContext context, OrderDetail order) {
    // Use the order's data first, then the customer's own details
    final name = order.customerName.isNotEmpty
        ? order.customerName
        : (_customer?.name ?? '');
    final code = order.customerCode.isNotEmpty
        ? order.customerCode
        : (_customer?.code ?? '');
    final phone = order.customerPhone.isNotEmpty
        ? order.customerPhone
        : (_customer?.phone ?? '');
    final address = order.customerAddress.isNotEmpty
        ? order.customerAddress
        : (_customer?.address ?? '');
    final imageUrl = order.customerImageUrl ?? _customer?.imageUrl;

    return _card(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppNetworkImage(
                url: imageUrl,
                size: 56,
                icon: Icons.storefront_outlined,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty ? name : 'Customer #${order.customerId}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    if (code.isNotEmpty)
                      Text(
                        'Code: $code',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textGrey),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          _infoRow(Icons.calendar_today_outlined, order.dateTimeLabel),
          if (phone.isNotEmpty) _infoRow(Icons.phone_outlined, phone),
          if (address.isNotEmpty)
            _infoRow(Icons.location_on_outlined, address),
        ],
      ),
    );
  }

  Widget _itemRow(OrderItem item) {
    final qty = item.quantity.toStringAsFixed(item.quantity % 1 == 0 ? 0 : 1);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [

      AppNetworkImage(
      url: item.imageUrl,
        size: 56,
        icon: Icons.image, // placeholder, same as the products page
      ),
      const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                // const SizedBox(height: 2),
                Text(
                  '$qty × ${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            item.total.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemsCard(BuildContext context, OrderDetail order) {
    if (order.items.isEmpty) {
      return _card(
        context,
        child: const Text(
          'No item details were sent for this order.',
          style: TextStyle(color: AppColors.textGrey),
        ),
      );
    }

    return _card(
      context,
      child: Column(
        children: [
          for (var i = 0; i < order.items.length; i++) ...[
            _itemRow(order.items[i]),
            if (i != order.items.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  Widget _amountRow(String label, double value, {Color? color, bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 22 : 18,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: color,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value.toStringAsFixed(2), style: style),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context, OrderDetail order) {
    return _card(
      context,
      child: Column(
        children: [
          _amountRow('Total', order.total),
          _amountRow('Discount', 0, color: AppColors.primaryDark),
          const Divider(height: 20),
          _amountRow(
            'Grand Total',
            order.remaining,
            color: order.remaining > 0 ? AppColors.error : AppColors.primaryDark,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const OrderDetailShimmer();

    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () {
          setState(() {
            _error = null;
            _isLoading = true;
          });
          _load();
        },
      );
    }

    final order = _order!;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // _headerCard(context, order),
          // const SizedBox(height: 16),
          _customerCard(context, order),
          _sectionTitle('Items (${order.items.length})'),
          _itemsCard(context, order),
          const SizedBox(height: 16),
          _summaryCard(context, order),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.invoiceNo.isEmpty ? 'Order' : widget.invoiceNo),
      ),
      body: _buildBody(),
    );
  }
}