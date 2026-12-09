import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/network/api_exception.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../../widgets/customer_tile.dart';
import '../../widgets/error_view.dart';

class CustomersScreen extends StatefulWidget {
  final ValueNotifier<String> searchQuery; // text typed in the app bar
  final void Function(CustomerModel customer)? onCustomerTap; // tile tapped

  const CustomersScreen({
    super.key,
    required this.searchQuery,
    this.onCustomerTap,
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

  // Runs when the user types in the app bar search box
  void _onSearchChanged() {
    _debounce?.cancel(); // restart the wait while the user is still typing

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final text = widget.searchQuery.value.trim();
      if (text == _search) return; // nothing changed

      setState(() {
        _search = text;
        _isLoading = true; // show the loader
      });
      _loadFirstPage();
    });
  }

  // Load the next page when the user is close to the bottom
  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // Page 1 of the current search. Also used by pull-to-refresh.
  Future<void> _loadFirstPage() async {
    final term = _search; // remember which search this request is for

    try {
      final page = await _service.getPage(1, search: term);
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
    } catch (_) {
      if (!mounted || term != _search) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  // The last row of the list
  Widget _buildFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadMoreFailed) {
      return TextButton(
        onPressed: _loadMore,
        child: const Text('Could not load more. Tap to retry'),
      );
    }
    return const SizedBox(height: 16);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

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

    if (_customers.isEmpty) {
      return Center(
        child: Text(
          _search.isEmpty
              ? 'No customers found'
              : 'No customers found for "$_search"',
        ),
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
        itemCount: _customers.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
        itemBuilder: (_, index) {
          if (index == _customers.length) return _buildFooter();
          final customer = _customers[index];
          return CustomerTile(
            customer: customer,
            onTap: widget.onCustomerTap == null
                ? null
                : () => widget.onCustomerTap!(customer),
          );
        },
      ),
    );
  }
}