import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../models/dashboard_model.dart';
import '../../services/order_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/order_tile.dart';
import '../../widgets/skeletons.dart';
import 'order_detail_screen.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/app_date_range_filter.dart';

class OrdersScreen extends StatefulWidget {
  final String? customerId; // only the orders of this customer
  final String customerName; // shown under the title

  const OrdersScreen({super.key, this.customerId, this.customerName = ''});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _service = OrderService();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  final List<RecentOrder> _orders = [];
  int _nextPage = 1;
  bool _hasMore = true;

  bool _isSearching = false; // is the search box open?
  String _search = ''; // the search text currently applied
  DateTimeRange? _dateRange; // the date chosen in the calendar (null = all dates)

  // Every load gets a number. If a newer load starts, the older one is ignored.
  int _requestId = 0;

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  String? _error;

  // "2026-12-16" or null, the format the API understands
  String? get _fromDate =>
      _dateRange == null ? null : dateKey(_dateRange!.start);

  String? get _toDate =>
      _dateRange == null ? null : dateKey(_dateRange!.end);
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // Start again from page 1 with the current search and date
  void _reload() {
    setState(() {
      _isLoading = true; // shows the shimmer
      _error = null;
      _orders.clear();
      _nextPage = 1;
      _hasMore = true;
      _loadMoreFailed = false;
    });

    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _loadFirstPage();
  }

  // Search icon: opens the search box, or closes it and clears the search
  void _toggleSearch() {
    if (_isSearching) {
      _debounce?.cancel();
      _searchController.clear();
      final hadSearch = _search.isNotEmpty;
      setState(() {
        _isSearching = false;
        _search = '';
      });
      if (hadSearch) _reload();
    } else {
      setState(() => _isSearching = true);
    }
  }

  // Runs when the user types. Waits 0.5 seconds after the last key.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final text = value.trim();
      if (text == _search) return; // nothing changed

      _search = text;
      _reload();
    });
  }



  // Page 1. Also used by pull-to-refresh.
  Future<void> _loadFirstPage() async {
    final requestId = ++_requestId;

    try {
      final page = await _service.getPage(
        1,
        customerId: widget.customerId,
        search: _search,
        fromDate: _fromDate,
        toDate: _toDate,
      );
      if (!mounted || requestId != _requestId) return; // a newer load started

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
      if (!mounted || requestId != _requestId) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _error = 'Could not load orders.');
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    final requestId = _requestId;

    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await _service.getPage(
        _nextPage,
        customerId: widget.customerId,
        search: _search,
        fromDate: _fromDate,
        toDate: _toDate,
      );
      if (!mounted || requestId != _requestId) return;

      // Keep only orders we don't have yet
      final known = _orders.map((o) => o.id).toSet();
      final fresh = page.orders.where((o) => !known.contains(o.id)).toList();

      setState(() {
        _orders.addAll(fresh);
        _hasMore = page.hasMore && fresh.isNotEmpty;
        _nextPage++;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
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

  // Shows the chosen date. The x removes it.
  // Widget _buildDateChip() {
  //   return Padding(
  //     padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
  //     child: Align(
  //       alignment: Alignment.centerLeft,
  //       child: Chip(
  //         avatar: const Icon(Icons.event, size: 18, color: AppColors.primary),
  //         label: Text('Date: ${longDateText(_dateText!)}'),
  //         onDeleted: _clearDate,
  //       ),
  //     ),
  //   );
  // }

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
      final isFiltered = _search.isNotEmpty || _dateRange != null;
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: isFiltered ? 'No orders found' : 'No orders yet',
        message: isFiltered
            ? 'Try a different search or date.'
            : 'Orders you place will show up here.',
        onRefresh: _loadFirstPage,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
      appBar: AppBar(
        // The title is the search box while searching
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            hintText: 'Search orders...',
            filled: false,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Orders'),
            if (widget.customerName.isNotEmpty)
              Text(
                widget.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Filter by date range',
            icon: Icon(
              _dateRange == null
                  ? Icons.calendar_month_outlined
                  : Icons.calendar_month,
              color: _dateRange == null ? null : AppColors.primary,
            ),
            onPressed: () async {
              final picked = await AppDateRangeFilter.pickRange(
                context,
                _dateRange,
              );

              if (picked != null) {
                setState(() => _dateRange = picked);
                _reload();
              }
            },
          ),
          if (_dateRange != null)
            IconButton(
              tooltip: 'Clear date filter',
              icon: const Icon(Icons.filter_alt_off_rounded),
              onPressed: () {
                setState(() => _dateRange = null);
                _reload();
              },
            ),
        ],
      ),
      body: _buildBody(),
    );
  }
}