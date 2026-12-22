import 'package:flutter/material.dart';
import '../../core/network/api_exception.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/cart_icon_button.dart';
import '../../widgets/cart_message.dart';
import '../../widgets/customer_banner.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_tile.dart';
import '../../widgets/skeletons.dart';
import '../../widgets/empty_state_view.dart';

class CategoryProductsScreen extends StatefulWidget {
  final CategoryModel category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final _service = ProductService();
  final _scrollController = ScrollController();

  final List<ProductModel> _products = [];
  bool _inStockOnly = true; // In stock is selected when the screen opens
  int _nextPage = 1;
  bool _hasMore = true;

  bool _isLoading = true; // first load
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  String? _error;

  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _query = '';

  // Empty = no search parameter (in stock). 'all' = every product.
  String get _apiSearch => _inStockOnly ? '' : 'all';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Products matching the typed name (checked inside the app)
  List<ProductModel> get _results {
    final text = _query.trim().toLowerCase();
    if (text.isEmpty) return _products;
    return _products.where((p) => p.name.toLowerCase().contains(text)).toList();
  }

  void _setInStockOnly(bool value) {
    if (value == _inStockOnly) return;

    setState(() {
      _inStockOnly = value;
      _error = null;
      _isLoading = true;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _loadFirstPage();
  }

  void _toggleSearch() {
    setState(() {
      if (_isSearching) {
        _searchController.clear();
        _query = '';
      }
      _isSearching = !_isSearching;
    });
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // If the list is too short to scroll (for example after a name search),
  // keep loading pages until it fills the screen or there are no more pages.
  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_hasMore || _loadMoreFailed) return;

      final isShort = !_scrollController.hasClients ||
          _scrollController.position.maxScrollExtent <= 0;
      if (isShort) _loadMore();
    });
  }

  Future<void> _loadFirstPage() async {
    final key = _apiSearch;

    try {
      final page = await _service.getCategoryPage(
        widget.category.id,
        1,
        search: key,
      );
      if (!mounted || key != _apiSearch) return;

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
      if (!mounted || key != _apiSearch) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || key != _apiSearch) return;
      setState(() => _error = 'Could not load products.');
    } finally {
      if (mounted && key == _apiSearch) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    final key = _apiSearch;

    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await _service.getCategoryPage(
        widget.category.id,
        _nextPage,
        search: key,
      );
      if (!mounted || key != _apiSearch) return;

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
      if (!mounted || key != _apiSearch) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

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

  Widget _buildBody() {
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

    final results = _results;

    if (results.isEmpty) {
      if (_loadMoreFailed) {
        return ErrorView(
          message: 'Could not load more products.',
          onRetry: _loadMore,
        );
      }
      if (_hasMore) return const ProductListShimmer(); // still looking
      final searching = _query.trim().isNotEmpty;
      return EmptyStateView(
        icon: Icons.inventory_2_outlined,
        title: searching ? 'No results found' : 'No products yet',
        message: searching
            ? 'Nothing matches "$_query".'
            : _inStockOnly
            ? 'No in-stock products in this category.'
            : 'No products in this category.',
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
        itemCount: results.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
        itemBuilder: (_, index) {
          if (index == results.length) return _buildFooter();

          final product = results[index];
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
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: (value) {
            setState(() => _query = value);
            _fillScreen(); // look through more pages if needed
          },
          decoration: const InputDecoration(
            hintText: 'Search products...',
            filled: false,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        )
            : Text(widget.category.name),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          const CartIconButton(),
        ],
      ),
      body: Column(
        children: [
          const CustomerBanner(),
          _buildFilterBar(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}