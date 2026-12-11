import 'package:flutter/material.dart';
import '../../core/cart/cart_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/cart_icon_button.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_tile.dart';
import '../../widgets/customer_banner.dart';
import '../../widgets/skeletons.dart';
import '../../widgets/cart_message.dart';

class CategoryProductsScreen extends StatefulWidget {
  final CategoryModel category;

  const CategoryProductsScreen({super.key, required this.category});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final _service = ProductService();

  List<ProductModel> _products = [];
  bool _isLoading = true;
  String? _error;

  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await _service.getByCategory(widget.category.id);
      if (!mounted) return;
      setState(() {
        _products = list;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load products.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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

  // void _addToCart(ProductModel product, int quantity) {
  //   cartController.add(product, quantity);
  //
  //   ScaffoldMessenger.of(context).hideCurrentSnackBar();
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       behavior: SnackBarBehavior.floating,
  //       backgroundColor: AppColors.primaryDark,
  //       margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  //       duration: const Duration(seconds: 2),
  //       content: Row(
  //         children: [
  //           const Icon(Icons.check_circle, color: Colors.white),
  //           const SizedBox(width: 12),
  //           Expanded(
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const Text(
  //                   'Added to cart',
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontWeight: FontWeight.w700,
  //                   ),
  //                 ),
  //                 Text(
  //                   '$quantity × ${product.name}',
  //                   maxLines: 1,
  //                   overflow: TextOverflow.ellipsis,
  //                   style: const TextStyle(color: Colors.white),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildBody() {
    if (_isLoading) {
      return const ProductListShimmer();
    }

    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () {
          setState(() => _isLoading = true);
          _load();
        },
      );
    }

    if (_products.isEmpty) {
      return const Center(child: Text('No products in this category'));
    }

    // Filter by the search text (updates on every keystroke)
    final text = _query.trim().toLowerCase();
    final results =
    _products.where((p) => p.name.toLowerCase().contains(text)).toList();

    if (results.isEmpty) {
      return Center(child: Text('No products found for "$_query"'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: results.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
        itemBuilder: (_, index) {
          final product = results[index];
          return ProductTile(
            key: ValueKey(product.id), // keeps each tile's quantity
            product: product,
            onAddToCart: (quantity) => addToCartWithMessage(context, product, quantity),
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
          onChanged: (value) => setState(() => _query = value),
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
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}