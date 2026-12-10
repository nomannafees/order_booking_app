import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/dashboard_model.dart';
import '../../models/user_model.dart';
import '../../services/dashboard_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/dashboard/active_cart_card.dart';
import '../../widgets/dashboard/dashboard_header.dart';
import '../../widgets/dashboard/dashboard_skeleton.dart';
import '../../widgets/dashboard/quick_actions.dart';
import '../../widgets/dashboard/recent_orders_section.dart';
import '../../widgets/dashboard/stat_card.dart';
import '../../widgets/dashboard/weekly_sales_chart.dart';
import '../../widgets/error_view.dart';

class DashboardScreen extends StatefulWidget {
  final void Function(int tabIndex) onOpenTab; // switches the Home tab

  const DashboardScreen({super.key, required this.onOpenTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dashboardService = DashboardService();
  final _profileService = ProfileService();

  DashboardData? _data;
  UserModel? _user;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // The name is optional: if it fails, the dashboard still shows
  Future<UserModel?> _loadUser() async {
    try {
      return await _profileService.getProfile();
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    try {
      final userFuture = _loadUser(); // runs at the same time
      final data = await _dashboardService.getDashboard();
      final user = await userFuture;

      if (!mounted) return;
      setState(() {
        _data = data;
        _user = user;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the dashboard.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const DashboardSkeleton();

    if (_error != null) {
      return ErrorView(
        message: _error!,
        onRetry: () {
          setState(() {
            _error = null;
            _isLoading = true;
          });
          _load();
        },
      );
    }

    final data = _data!;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          DashboardHeader(
            name: _user?.name ?? '',
            imageUrl: _user?.imageUrl,
            data: data,
          ),
          const SizedBox(height: 16),

          // 2 x 2 stat cards
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 142,
            ),
            children: [
              StatCard(
                icon: Icons.receipt_long_outlined,
                label: 'Orders Today',
                value: '${data.todayOrders}',
                color: AppColors.primary,
              ),
              StatCard(
                icon: Icons.people_alt_outlined,
                label: 'Customers',
                value: '${data.customers}',
                color: const Color(0xFF3B82F6),
              ),
              StatCard(
                icon: Icons.category_outlined,
                label: 'Categories',
                value: '${data.categories}',
                color: const Color(0xFFF59E0B),
              ),
              StatCard(
                icon: Icons.trending_up,
                label: 'Avg. Order',
                value: formatAmount(data.averageOrder),
                color: const Color(0xFF8B5CF6),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _sectionTitle('Quick actions'),
          QuickActions(onOpenTab: widget.onOpenTab),
          const SizedBox(height: 24),

          WeeklySalesChart(values: data.weeklySales, total: data.weekTotal),
          const SizedBox(height: 24),

          const ActiveCartCard(), // only visible when the cart has items
          const RecentOrdersSection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}