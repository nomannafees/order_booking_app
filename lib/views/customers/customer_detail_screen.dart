import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_detail_model.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../../widgets/error_view.dart';
import 'customer_ledger_screen.dart';
import '../orders/orders_screen.dart';
import '../../services/auth_service.dart';
import '../../widgets/confirm_dialog.dart';
import '../auth/LoginScreen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/app_menu_item.dart';
import '../../widgets/customer_detail_shimmer.dart';
import '../../core/storage/user_storage.dart';
import '../../models/user_model.dart';
class CustomerDetailScreen extends StatefulWidget {
  final CustomerModel customer; // from the list (id, phone, area)
  final bool isSelfView;
  const CustomerDetailScreen({super.key, required this.customer, this.isSelfView = false,
  });

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _service = CustomerService();

  CustomerDetail? _detail;
  bool _isLoading = true;
  String? _error;

  UserModel? _user; // the logged-in customer, saved at login

  @override
  void initState() {
    super.initState();
    userNotifier.addListener(_onUserChanged);
    if (widget.isSelfView) _loadUser();
    _load();
  }

  @override
  void dispose() {
    userNotifier.removeListener(_onUserChanged);
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await UserStorage.read();
    if (mounted && user != null) setState(() => _user = user);
  }

  void _onUserChanged() {
    final user = userNotifier.value;
    if (mounted && widget.isSelfView && user != null) {
      setState(() => _user = user);
    }
  }

  Future<void> _load({bool silent = false}) async {
    // silent = pull-to-refresh: keep the screen as it is while loading
    if (!silent) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final detail = await _service.getDetail(widget.customer.id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      _showLoadError(e.message, silent);
    } catch (_) {
      if (!mounted) return;
      _showLoadError('Could not load the customer details.', silent);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // A failed refresh keeps the old data and shows a message instead
  void _showLoadError(String message, bool silent) {
    if (silent && _detail != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } else {
      setState(() => _error = message);
    }
  }

  Future<void> _openOrders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersScreen(
          customerId: widget.customer.id,
          customerName: _detail?.name ?? widget.customer.name,
        ),
      ),
    );
    if (mounted) _load(silent: true);
  }

  Future<void> _openLedger() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerLedgerScreen(
          customerId: widget.customer.id,
          customerName: _detail?.name ?? widget.customer.name,
          canAddPayment: !widget.isSelfView,
        ),
      ),
    );
    if (mounted) _load(silent: true);
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'Are you sure you want to log out?',
      confirmText: 'Log out',
      icon: Icons.logout,
      isDanger: true,
    );
    if (!confirmed || !mounted) return;

    await AuthService().logout();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const CustomerDetailShimmer();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final detail = _detail!;
    return RefreshIndicator(
      onRefresh: () => _load(silent: true),

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        children: [
          _HeaderCard(
            detail: detail,
            phone: widget.customer.phone,
            area: widget.customer.area,
            imageUrl: widget.isSelfView
                ? (_user?.imageUrl ?? detail.imageUrl)
                : detail.imageUrl,

          ),
          const SizedBox(height: 20),

          const Text(
            'Account summary',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Opening Balance',
                  value: detail.openingBalance,
                  icon: Icons.account_balance_wallet_outlined,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'Total Sales',
                  value: detail.totalSales,
                  icon: Icons.shopping_bag_outlined,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Payments Received',
                  value: detail.paymentsReceived,
                  icon: Icons.payments_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'Total remaining',
                  value: detail.totalRemaining,
                  icon: Icons.hourglass_bottom_rounded,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Total Amount Due',
                  value: detail.totalBalance,
                  icon: Icons.credit_card_outlined,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // The two buttons
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.receipt_long,
                  label: 'Orders',
                  subtitle: 'All orders of this customer',
                  filled: true,
                  onTap: _openOrders,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.swap_vert_rounded,
                  label: 'Debit / Credit',
                  subtitle: 'Payments with dates',
                  filled: false,
                  onTap: _openLedger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSelfView ? 'My account' : 'Customer details'),
        automaticallyImplyLeading: !widget.isSelfView, // no back arrow on the first page
        actions: [

            if (widget.isSelfView)
              PopupMenuButton<String>(
                position: PopupMenuPosition.under,
                offset: const Offset(0, 8),
                icon: const Icon(Icons.more_vert),
                color: Theme.of(context).brightness == Brightness.dark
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
                  if (value == 'Debit/Credit') _openLedger();
                  if (value == 'settings') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  }
                  if (value == 'logout') _logout();
                },
                itemBuilder: (_) => [
                  appMenuItem('orders', Icons.receipt_long_outlined, 'Orders'),
                  appMenuItem('Debit/Credit', Icons.swap_vert_rounded, 'Debit/Credit'),
                  appMenuItem('settings', Icons.settings_outlined, 'Settings'),
                  PopupMenuDivider(
                    height: 1,
                    thickness: 1,
                    color: Colors.grey.shade300,
                    indent: 16,
                    endIndent: 16,
                  ),
                  appMenuItem('logout', Icons.logout, 'Logout',
                      color: AppColors.error),
                ],
              ),
        ],
      ),
      body: _buildBody(),
    );
  }
}

// Green card at the top: name, code, address, phone, area and booker
class _HeaderCard extends StatelessWidget {
  final CustomerDetail detail;
  final String phone;
  final String area;
  final String? imageUrl;

  const _HeaderCard({
    required this.detail,
    required this.phone,
    required this.area,
    this.imageUrl,
  });

  // Soft decorative circle in the background
  Widget _circle(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // For a customer who is logged in, the area and phone come from the API
    final areaText = area.isNotEmpty ? area : detail.area;
    final phoneText = phone.isNotEmpty ? phone : detail.phone;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight.withValues(alpha: 0.70),
            AppColors.primaryDark.withValues(alpha: 0.75),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: _circle(130, 0.10),
          ),
          Positioned(
            right: 40,
            bottom: -50,
            child: _circle(100, 0.08),
          ),

         Padding(
           padding: const EdgeInsets.symmetric(
             horizontal: 20,
             vertical: 10,
           ),
           child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: imageUrl == null
                        ? const Icon(Icons.storefront_outlined,
                        color: Colors.white, size: 28)
                        : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                          Icons.storefront_outlined,
                          color: Colors.white,
                          size: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detail.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Code: ${detail.code}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: Colors.white24, height: 1),
              const SizedBox(height: 12),
              // Address on the left, area on the other side
              if (detail.address.isNotEmpty && areaText.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _HeaderLine(
                        icon: Icons.location_on_outlined,
                        text: detail.address,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _HeaderLine(
                        icon: Icons.map_outlined,
                        text: areaText,
                      ),
                    ),
                  ],
                )
              else ...[
                if (detail.address.isNotEmpty)
                  _HeaderLine(
                      icon: Icons.location_on_outlined, text: detail.address),
                if (areaText.isNotEmpty)
                  _HeaderLine(icon: Icons.map_outlined, text: areaText),
              ],
              if (phoneText.isNotEmpty)
                _HeaderLine(icon: Icons.phone_outlined, text: phoneText),
              if (detail.bookerName.isNotEmpty)
                _HeaderLine(
                  icon: Icons.badge_outlined,
                  text: 'Booker: ${detail.bookerName}',
                ),
            ],
                   ),
         ),
        ],
      ),
    );
  }
}

// One line of the header: small icon and text
class _HeaderLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeaderLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// Small card with an icon, a label and an amount
class _StatTile extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatAmount(value),
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Big button: filled (green gradient) or outlined
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = filled ? Colors.white : AppColors.primaryDark;

    return Container(
      decoration: BoxDecoration(
        gradient: filled ? AppColors.primaryGradient : null,
        borderRadius: BorderRadius.circular(18),
        border: filled
            ? null
            : Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: textColor, size: 28),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: filled ? Colors.white70 : AppColors.textGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
