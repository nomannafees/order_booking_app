import 'package:flutter/material.dart';
import '../../core/network/api_exception.dart';
import '../../models/dashboard_model.dart';
import '../../services/order_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/order_tile.dart';
import '../../widgets/skeletons.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _service = OrderService();
  final _scrollController = ScrollController();

  final List<RecentOrder> _orders = [];
  int _nextPage = 1;
  bool _hasMore = true;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // Page 1. Also used by pull-to-refresh.
  Future<void> _loadFirstPage() async {
    try {
      final page = await _service.getPage(1);
      if (!mounted) return;
      setState(() {
        _orders
          ..clear()
          ..addAll(page.orders);
        _hasMore = page.hasMore;
        _nextPage = 2;
        _loadMoreFailed = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load orders.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await _service.getPage(_nextPage);
      if (!mounted) return;

      // Keep only orders we don't have yet
      final known = _orders.map((o) => o.id).toSet();
      final fresh = page.orders.where((o) => !known.contains(o.id)).toList();

      setState(() {
        _orders.addAll(fresh);
        _hasMore = page.hasMore && fresh.isNotEmpty;
        _nextPage++;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Widget _buildFooter() {
    if (_isLoadingMore) return const OrderMoreShimmer();

    if (_loadMoreFailed) {
      return TextButton(
        onPressed: _loadMore,
        child: const Text('Could not load more. Tap to retry'),
      );
    }
    return const SizedBox(height: 16);
  }

  Widget _buildBody() {
    if (_isLoading) return const OrderListShimmer();

    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () {
          setState(() {
            _error = null;
            _isLoading = true;
          });
          _loadFirstPage();
        },
      );
    }

    if (_orders.isEmpty) {
      return const Center(child: Text('No orders yet'));
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _orders.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
        itemBuilder: (_, index) {
          if (index == _orders.length) return _buildFooter();

          final order = _orders[index];
          return OrderTile(
            order: order,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderDetailScreen(
                    orderId: order.id,
                    invoiceNo: order.invoiceNo,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: _buildBody(),
    );
  }
}