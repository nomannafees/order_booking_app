import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../auth/LoginScreen.dart';
import '../categories/categories_screen.dart';
import '../customers/customers_screen.dart';
import '../products/products_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/keep_alive_page.dart';
import '../../widgets/cart_icon_button.dart';
import '../../core/cart/cart_controller.dart';
import '../../widgets/confirm_dialog.dart';
import 'package:flutter/services.dart';
import '../../models/customer_model.dart';
import '../orders/orders_screen.dart';
import '../customers/customer_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0; // 0 = Categories, so it opens first

  final _pageController = PageController();

  bool _isSearching = false;
  final _searchController = TextEditingController();
  final _searchQuery = ValueNotifier<String>('');

  final _customerSearch = ValueNotifier<String>('');
  final _productSearch = ValueNotifier<String>('');

// Tabs that have a search icon: Categories (1) and Customers (3)
  bool get _hasSearch => _currentIndex != 0;

  Future<void> _onBackPressed(bool didPop, Object? result) async {
    if (didPop) return;

    debugPrint('Back pressed on tab $_currentIndex'); // temporary, for testing

    // 1. The search box is open: close it first
    if (_isSearching) {
      _closeSearch();
      return;
    }

    // 2. On any tab except Home: go back to Home first
    if (_currentIndex != 0) {
      _openTab(0);
      return;
    }

    // 3. On Home: ask before leaving the app
    final count = cartController.count;

    final exit = await showConfirmDialog(
      context,
      title: 'Exit app?',
      message: count > 0
          ? 'Your cart has $count product${count == 1 ? '' : 's'} that will be lost.'
          : 'Are you sure you want to exit the app?',
      confirmText: 'Exit',
      icon: Icons.exit_to_app,
      isDanger: true,
    );
    if (exit) SystemNavigator.pop();
  }

// Sends the typed text to the tab that is open
  String get _searchHint {
    if (_currentIndex == 1) return 'Search categories...';
    if (_currentIndex == 2) return 'Search products...';
    return 'Search customers...';
  }

// Sends the typed text to the tab that is open
  void _onSearchChanged(String value) {
    if (_currentIndex == 1) _searchQuery.value = value;
    if (_currentIndex == 2) _productSearch.value = value;
    if (_currentIndex == 3) _customerSearch.value = value;
  }

  void _closeSearch() {
    _searchController.clear();
    _searchQuery.value = '';
    _customerSearch.value = '';
    _productSearch.value = '';
    setState(() => _isSearching = false);
  }
  void _toggleSearch() {
    if (_isSearching) {
      _closeSearch();
    } else {
      setState(() => _isSearching = true);
    }
  }

  // A customer tile was tapped: select the customer and go to Categories
  Future<void> _openCategoriesFor(CustomerModel customer) async {
    final current = cartController.customer;
    final count = cartController.count;

    // The cart already has items for another customer: ask first
    if (count > 0 && current != null && current.id != customer.id) {
      final move = await showConfirmDialog(
        context,
        title: 'Change customer?',
        message:
        'Your cart has $count product${count == 1 ? '' : 's'} for ${current.name}. '
            'They will be moved to ${customer.name}.',
        confirmText: 'Move items',
        icon: Icons.swap_horiz,
      );
      if (!move) return;
    }

    cartController.setCustomer(customer);

    _pageController.animateToPage(
      1, // the Categories tab
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _openCustomerDetail(CustomerModel customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerDetailScreen(customer: customer),
      ),
    );
  }

  // Used by the dashboard shortcuts to switch tabs
  void _openTab(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _searchQuery.dispose();
    _customerSearch.dispose();
    _productSearch.dispose();
    super.dispose();
  }

  // Same order as the tabs below
  final _titles = const ['Home', 'Categories', 'Products', 'Customers'];
  late final _screens = [
    KeepAlivePage(child: DashboardScreen(onOpenTab: _openTab)),
    KeepAlivePage(child: CategoriesScreen(searchQuery: _searchQuery)),
    KeepAlivePage(child: ProductsScreen(searchQuery: _productSearch)),
    KeepAlivePage(
      child: CustomersScreen(
        searchQuery: _customerSearch,
        onCustomerTap: _openCategoriesFor,
        onBalanceTap: _openCustomerDetail,
      ),
    ),
  ];



  Future<void> _logout() async {
    final count = cartController.count;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: count > 0
          ? 'Your cart has $count product${count == 1
          ? ''
          : 's'} that will be cleared.'
          : 'Are you sure you want to log out?',
      confirmText: 'Log out',
      icon: Icons.logout,
      isDanger: true,
    );
    if (!confirmed || !mounted) return;

    await AuthService().logout();
    cartController.clear(); // the next user starts with an empty cart
    if (!mounted) return;

    // Remove all previous screens so back can't return to Home
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }
  void _openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrdersScreen()),
    );
  }

  PopupMenuItem<String> _menuItem(String value,
      IconData icon,
      String text, {
        Color? color,
        Color? textColor,
      }) {
    final itemColor = color ?? AppColors.primary;

    return PopupMenuItem<String>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: itemColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: itemColor),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: _onBackPressed,
        child: Scaffold(
          appBar: AppBar(
            title: (_isSearching && _hasSearch)
                ? TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: _searchHint,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            )
                : Text(_titles[_currentIndex]), // changes with the tab
            actions: [
              if (_hasSearch)
                IconButton(
                  icon: Icon(_isSearching ? Icons.close : Icons.search),
                  onPressed: _toggleSearch,
                ),
              const CartIconButton(),
              PopupMenuButton<String>(
                position: PopupMenuPosition.under,
                offset: const Offset(0, 8),
                icon: const Icon(Icons.more_vert),
                color: Theme
                    .of(context)
                    .brightness == Brightness.dark
                    ? const Color(0xFF1E1E1E)
                    : Colors.white,
                surfaceTintColor: Colors.transparent,
                elevation: 8,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onSelected: (value) {
                  if (value == 'orders') _openOrders();
                  if (value == 'settings') _openSettings();
                  if (value == 'logout') _logout();
                },
                itemBuilder: (_) =>
                [
                  _menuItem('orders', Icons.receipt_long_outlined, 'Orders'),
                  _menuItem('settings', Icons.settings_outlined, 'Settings'),
                  PopupMenuDivider(
                    height: 1,
                    thickness: 1,
                    color: Colors.grey.shade300,
                    indent: 16,
                    endIndent: 16,
                  ),
                  _menuItem(
                    'logout',
                    Icons.logout,
                    'Logout',
                    color: AppColors.error,
                    // textColor: AppColors.textDark,
                  ),
                ],
              ),
            ],
          ),

          // Shows the selected tab. IndexedStack keeps every tab alive,
          // so scroll position and loaded data are not lost when you switch.
          body: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
              if (_isSearching) _closeSearch();
            },
            children: _screens,
          ),

          // The 4 tabs at the bottom
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            indicatorColor: AppColors.primary.withValues(alpha: 0.15),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.primary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category, color: AppColors.primary),
                label: 'Categories',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2, color: AppColors.primary),
                label: 'Products',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people, color: AppColors.primary),
                label: 'Customers',
              ),

            ],
          ),
        ),
    );
    }
}