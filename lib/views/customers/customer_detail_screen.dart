import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../models/customer_detail_model.dart';
import '../../models/customer_model.dart';
import '../../services/customer_service.dart';
import '../../widgets/error_view.dart';
import 'customer_ledger_screen.dart';
import 'customer_orders_screen.dart';

class CustomerDetailScreen extends StatefulWidget {
  final CustomerModel customer; // from the list (id, phone, area)

  const CustomerDetailScreen({super.key, required this.customer});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final _service = CustomerService();

  CustomerDetail? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final detail = await _service.getDetail(widget.customer.id);
      if (!mounted) return;
      setState(() => _detail = detail);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the customer details.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerOrdersScreen(
          customerId: widget.customer.id,
          customerName: widget.customer.name,
        ),
      ),
    );
  }

  void _openLedger() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerLedgerScreen(
          customerId: widget.customer.id,
          customerName: widget.customer.name,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final detail = _detail!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _HeaderCard(
          detail: detail,
          phone: widget.customer.phone,
          area: widget.customer.area,
        ),
        const SizedBox(height: 20),

        const Text(
          'Account summary',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Opening balance',
                value: detail.openingBalance,
                icon: Icons.account_balance_wallet_outlined,
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Total sales',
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
                label: 'Payments received',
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
                label: 'Credit sales',
                value: detail.creditSales,
                icon: Icons.credit_card_outlined,
                color: const Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Credit remaining',
                value: detail.creditRemaining,
                icon: Icons.pending_actions_outlined,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customer details')),
      body: _buildBody(),
    );
  }
}

// Green card at the top: name, code, address, phone, area and booker
class _HeaderCard extends StatelessWidget {
  final CustomerDetail detail;
  final String phone;
  final String area;

  const _HeaderCard({
    required this.detail,
    required this.phone,
    required this.area,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: Colors.white,
                  size: 28,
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
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Code: ${detail.code}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),
          if (detail.address.isNotEmpty)
            _HeaderLine(icon: Icons.location_on_outlined, text: detail.address),
          if (area.isNotEmpty)
            _HeaderLine(icon: Icons.map_outlined, text: area),
          if (phone.isNotEmpty)
            _HeaderLine(icon: Icons.phone_outlined, text: phone),
          if (detail.bookerName.isNotEmpty)
            _HeaderLine(
              icon: Icons.badge_outlined,
              text: 'Booker: ${detail.bookerName}',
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
          Icon(icon, size: 16, color: Colors.white70),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 14),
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
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatAmount(value),
              style: TextStyle(
                fontSize: 20,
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