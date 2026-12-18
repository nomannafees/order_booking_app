// import 'package:flutter/material.dart';
// import '../../core/constants/app_colors.dart';
// import '../../core/network/api_exception.dart';
// import '../../models/dashboard_model.dart';
// import '../../services/order_service.dart';
// import '../../widgets/error_view.dart';
// import '../../widgets/order_tile.dart';
// import '../orders/order_detail_screen.dart';
//
// class CustomerOrdersScreen extends StatefulWidget {
//   final String customerId;
//   final String customerName;
//
//   const CustomerOrdersScreen({
//     super.key,
//     required this.customerId,
//     required this.customerName,
//   });
//
//   @override
//   State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
// }
//
// class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
//   List<RecentOrder> _orders = [];
//   bool _isLoading = true;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }
//
//   Future<void> _load() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//
//     try {
//       final orders = await OrderService().getCustomerOrders(widget.customerId);
//       if (!mounted) return;
//       setState(() => _orders = orders);
//     } on ApiException catch (e) {
//       if (!mounted) return;
//       setState(() => _error = e.message);
//     } catch (_) {
//       if (!mounted) return;
//       setState(() => _error = 'Could not load the orders.');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   Widget _buildBody() {
//     if (_isLoading) return const Center(child: CircularProgressIndicator());
//     if (_error != null) return ErrorView(message: _error!, onRetry: _load);
//     if (_orders.isEmpty) {
//       return const Center(child: Text('No orders found for this customer'));
//     }
//
//     return ListView.separated(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       itemCount: _orders.length,
//       separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
//       itemBuilder: (_, index) {
//         final order = _orders[index];
//         return OrderTile(
//           order: order,
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => OrderDetailScreen(
//                   orderId: order.id,
//                   invoiceNo: order.invoiceNo,
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Orders'),
//             Text(
//               widget.customerName,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.primaryDark,
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: _buildBody(),
//     );
//   }
// }