import 'package:flutter/material.dart';
import '../../core/network/api_exception.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';
import '../../widgets/category_tile.dart';
import '../../widgets/error_view.dart';
import 'category_products_screen.dart';
import '../../widgets/customer_banner.dart';
import '../../widgets/skeletons.dart';
import '../../widgets/empty_state_view.dart';

class CategoriesScreen extends StatefulWidget {
  final ValueNotifier<String> searchQuery; // text typed in the app bar

  const CategoriesScreen({super.key, required this.searchQuery});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _service = CategoryService();

  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _service.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load categories.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CustomerBanner(), // shows who the order is for
        Expanded(child: _buildContent()),
      ],
    );
  }
  Widget _buildContent() {
    if (_isLoading) {
      return const CategoryGridShimmer();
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

    // Rebuilds every time the search text changes (real-time search)
    return ValueListenableBuilder<String>(
      valueListenable: widget.searchQuery,
      builder: (_, query, __) {
        final text = query.trim().toLowerCase();
        final results = _categories
            .where((c) => c.name.toLowerCase().contains(text))
            .toList();

        if (results.isEmpty) {
          return EmptyStateView(
            icon: Icons.category_outlined,
            title: text.isEmpty ? 'No categories yet' : 'No results found',
            message: text.isEmpty
                ? 'Pull down to refresh.'
                : 'Nothing matches "$query".',
            onRefresh: _load,
          );
        }

        // Pull down to refresh
        return RefreshIndicator(
          onRefresh: _load,
          child: GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: results.length,
            itemBuilder: (_, index) {
              final category = results[index];
              return CategoryTile(
                category: category,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryProductsScreen(category: category),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}