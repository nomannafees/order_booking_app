import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/cart_message.dart';
import '../../widgets/customer_banner.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_tile.dart';
import '../../widgets/skeletons.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/empty_state_view.dart';

class ProductsScreen extends StatefulWidget {
  final ValueNotifier<String> searchQuery; // text typed in the app bar

  const ProductsScreen({super.key, required this.searchQuery});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _service = ProductService();
  final _scrollController = ScrollController();
  Timer? _debounce;

  final List<ProductModel> _products = [];
  String _search = ''; // the search text currently applied
  bool _inStockOnly = true; // the filter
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

  // The products shown: all of them, or only those in stock
  // What goes after ?search= : the typed text, or "all" when All is selected.
  // Empty means no search parameter (the server then sends in-stock products).
  String get _apiSearch =>
      _search.isNotEmpty ? _search : (_inStockOnly ? '' : 'all');

  String get _emptyText {
    final what = _inStockOnly ? 'in-stock products' : 'products';
    return _search.isEmpty ? 'No $what found' : 'No $what found for "$_search"';
  }

  // Runs when the user types in the app bar search box
  void _onSearchChanged() {
    _debounce?.cancel(); // wait until the user stops typing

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

  void _setInStockOnly(bool value) {
    if (value == _inStockOnly) return;

    setState(() {
      _inStockOnly = value;
      _error = null;
      _isLoading = true; // the server decides what is shown, so reload
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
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

  // Page 1 of the current search and filter. Also used by pull-to-refresh.
  Future<void> _loadFirstPage() async {
    final term = _apiSearch; // remember which request this is for

    try {
      final page = await _service.getPage(1, search: term);
      if (!mounted || term != _apiSearch) return; // changed meanwhile, ignore

      setState(() {
        _products
          ..clear()
          ..addAll(page.products);
        _hasMore = page.hasMore;
        _nextPage = 2;
        _loadMoreFailed = false;
        _error = null;
      });
      _fillScreen();
    } on ApiException catch (e) {
      if (!mounted || term != _apiSearch) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || term != _apiSearch) return;
      setState(() => _error = 'Could not load products.');
    } finally {
      if (mounted && term == _apiSearch) setState(() => _isLoading = false);
    }
  }

  // Page 2, 3, 4... of the current search and filter
  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    final term = _apiSearch;

    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await _service.getPage(_nextPage, search: term);
      if (!mounted || term != _apiSearch) return;

      // Keep only products we don't have yet
      final known = _products.map((p) => p.id).toSet();
      final fresh = page.products.where((p) => !known.contains(p.id)).toList();

      setState(() {
        _products.addAll(fresh);
        _hasMore = page.hasMore && fresh.isNotEmpty;
        _nextPage++;
      });
      _fillScreen();
    } catch (_) {
      if (!mounted || term != _apiSearch) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  // The last row of the list
  Widget _buildFooter() {
    if (_isLoadingMore) return const ProductMoreShimmer();

    if (_loadMoreFailed) {
      return TextButton(
        onPressed: _loadMore,
        child: const Text('Could not load more. Tap to retry'),
      );
    }
    return const SizedBox(height: 16);
  }

  // One filter chip
  // Widget _chip(String label, bool selected, VoidCallback onTap) {
  //   return ChoiceChip(
  //     label: Text(label),
  //     selected: selected,
  //     showCheckmark: false,
  //     selectedColor: AppColors.primary.withValues(alpha: 0.15),
  //     side: BorderSide(
  //       color: selected ? AppColors.primary : Theme.of(context).dividerColor,
  //     ),
  //     labelStyle: TextStyle(
  //       fontWeight: FontWeight.w600,
  //       color: selected ? AppColors.primaryDark : null,
  //     ),
  //     onSelected: (_) => onTap(),
  //   );
  // }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          AppFilterChip(
            label: 'In stock',
            selected: _inStockOnly,
            onTap: () => _setInStockOnly(true),
          ),
          const SizedBox(width: 8),

          AppFilterChip(
            label: 'All',
            selected: !_inStockOnly,
            onTap: () => _setInStockOnly(false),
          ),

        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const ProductListShimmer();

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

    final products = _products;

    if (products.isEmpty) {
      if (_loadMoreFailed) {
        return ErrorView(
          message: 'Could not load more products.',
          onRetry: _loadMore,
        );
      }
      if (_hasMore) return const ProductListShimmer(); // still looking
      return EmptyStateView(
        icon: Icons.shopping_bag_outlined,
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
        itemCount: products.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 84, color: Colors.black12,),
        itemBuilder: (_, index) {
          if (index == products.length) return _buildFooter();

          final product = products[index];
          return ProductTile(
            key: ValueKey(product.id), // keeps each tile's quantity
            product: product,
            onAddToCart: (quantity) =>
                addToCartWithMessage(context, product, quantity),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CustomerBanner(), // shows who the order is for
        _buildFilterBar(),
        Expanded(child: _buildContent()),
      ],
    );
  }
}