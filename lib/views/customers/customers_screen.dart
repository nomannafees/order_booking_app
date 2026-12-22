import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/network/api_exception.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/customer_tile.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeletons.dart';
import '../../widgets/empty_state_view.dart';

class CustomersScreen extends StatefulWidget {
  final ValueNotifier<String> searchQuery; // text typed in the app bar
  final void Function(CustomerModel customer)? onCustomerTap; // tile tapped
  final void Function(CustomerModel customer)? onBalanceTap; // balance tapped

  const CustomersScreen({
    super.key,
    required this.searchQuery,
    this.onCustomerTap,
    this.onBalanceTap,
  });
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _service = CustomerService();
  final _scrollController = ScrollController();
  Timer? _debounce;

  final List<CustomerModel> _customers = [];
  String _search = ''; // the search text currently applied
  bool _withBalanceOnly = false; // the filter
  int _nextPage = 1; // the page we will load next
  bool _hasMore = true; // does the server have more pages?

  bool _isLoading = true; // first load
  bool _isLoadingMore = false; // loading the next pages
  bool _loadMoreFailed = false;
  String? _error; // error of the first load

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    widget.searchQuery.addListener(_onSearchChanged);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.searchQuery.removeListener(_onSearchChanged);
    _scrollController.dispose();
    super.dispose();
  }

  // The customers shown: all of them, or only those with a balance
  List<CustomerModel> get _visibleCustomers => _customers;

  String get _emptyText {
    final what = _withBalanceOnly ? 'customers with a balance' : 'customers';
    return _search.isEmpty ? 'No $what found' : 'No $what found for "$_search"';
  }

  // Runs when the user types in the search box
  void _onSearchChanged() {
    _debounce?.cancel(); // restart the wait while the user is still typing

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final text = widget.searchQuery.value.trim();
      if (text == _search) return; // nothing changed

      setState(() {
        _search = text;
        _isLoading = true; // show the shimmer
      });
      _loadFirstPage();
    });
  }


  void _setBalanceOnly(bool value) {
    if (value == _withBalanceOnly) return;

    setState(() {
      _withBalanceOnly = value;
      _isLoading = true;
      _error = null;
      _loadMoreFailed = false;
      _customers.clear();
      _nextPage = 1;
      _hasMore = true;
    });

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }

    _loadFirstPage();
  }


  // Load the next page when the user is close to the bottom
  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // A filter can leave the list too short to scroll. In that case keep
  // loading pages until the list fills the screen or there are no more pages.
  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_hasMore || _loadMoreFailed) return;

      final isShort = !_scrollController.hasClients ||
          _scrollController.position.maxScrollExtent <= 0;
      if (isShort) _loadMore();
    });
  }

  // Page 1 of the current search. Also used by pull-to-refresh.
  Future<void> _loadFirstPage() async {
    final term = _search; // remember which search this request is for

    try {
      final page = await _service.getPage(
        1,
        search: term,
        balance: _withBalanceOnly ? 'with' : 'all',
      );
      if (!mounted || term != _search) return; // the search changed, ignore

      setState(() {
        _customers
          ..clear()
          ..addAll(page.customers);
        _hasMore = page.hasMore;
        _nextPage = 2;
        _loadMoreFailed = false;
        _error = null;
      });
      _fillScreen();
    } on ApiException catch (e) {
      if (!mounted || term != _search) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || term != _search) return;
      setState(() => _error = 'Could not load customers.');
    } finally {
      if (mounted && term == _search) setState(() => _isLoading = false);
    }
  }

  // Page 2, 3, 4... of the current search
  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    final term = _search;

    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await _service.getPage(_nextPage, search: term);
      if (!mounted || term != _search) return;

      setState(() {
        _customers.addAll(page.customers);
        _hasMore = page.hasMore;
        _nextPage++;
      });
      _fillScreen();
    } catch (_) {
      if (!mounted || term != _search) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  // The last row of the list
  Widget _buildFooter() {
    if (_isLoadingMore) return const CustomerMoreShimmer();

    if (_loadMoreFailed) {
      return TextButton(
        onPressed: _loadMore,
        child: const Text('Could not load more. Tap to retry'),
      );
    }
    return const SizedBox(height: 16);
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          AppFilterChip(
            label: 'All',
            selected: !_withBalanceOnly,
            onTap: () => _setBalanceOnly(false),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'With balance',
            selected: _withBalanceOnly,
            onTap: () => _setBalanceOnly(true),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const CustomerListShimmer();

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

    final customers = _visibleCustomers;

    if (customers.isEmpty) {
      if (_loadMoreFailed) {
        return ErrorView(
          message: 'Could not load more customers.',
          onRetry: _loadMore,
        );
      }
      if (_hasMore) return const CustomerListShimmer(); // still looking
      return EmptyStateView(
        icon: Icons.people_alt_outlined,
        title: _emptyText,
        message: 'Pull down to refresh.',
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
        // One extra row at the end for the loader, while more pages exist
        itemCount: customers.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
        itemBuilder: (_, index) {
          if (index == customers.length) return _buildFooter();

          final customer = customers[index];
          return CustomerTile(
            customer: customer,
            onTap: widget.onCustomerTap == null
                ? null
                : () => widget.onCustomerTap!(customer),
            onBalanceTap: widget.onBalanceTap == null
                ? null
                : () => widget.onBalanceTap!(customer),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilterBar(),
        Expanded(child: _buildContent()),
      ],
    );
  }
}