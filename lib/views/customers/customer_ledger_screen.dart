import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../models/ledger_entry_model.dart';
import '../../services/ledger_service.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/error_view.dart';

const _debitColor = AppColors.error; // red
const _creditColor = AppColors.primary; // green
const _openingColor = Color(0xFF3B82F6); // blue

class CustomerLedgerScreen extends StatefulWidget {
  final String customerId;
  final String customerName;

  const CustomerLedgerScreen({
    super.key,
    required this.customerId,
    required this.customerName,
  });

  @override
  State<CustomerLedgerScreen> createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends State<CustomerLedgerScreen> {
  CustomerLedger? _ledger;
  bool _isLoading = true;
  String? _error;
  String _filter = 'all'; // all, debit or credit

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
      final ledger = await LedgerService().getLedger(widget.customerId);
      if (!mounted) return;
      setState(() => _ledger = ledger);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the transactions.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // The lines that match the filter, newest first.
  // The opening balance is only shown in "All" (the totals do not include it).
  List<LedgerEntry> get _visible {
    final all = _ledger?.entries ?? <LedgerEntry>[];

    final list = switch (_filter) {
      'debit' => all.where((e) => !e.isOpening && e.isDebit).toList(),
      'credit' => all.where((e) => !e.isOpening && !e.isDebit).toList(),
      _ => all,
    };
    return list.reversed.toList();
  }

  Widget _buildTotals(CustomerLedger ledger) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _TotalBox(
                  label: 'Total debit',
                  value: ledger.totalDebit,
                  color: _debitColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TotalBox(
                  label: 'Total credit',
                  value: ledger.totalCredit,
                  color: _creditColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TotalBox(
                  label: 'Closing balance',
                  value: ledger.closingBalance,
                  color: _openingColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          AppFilterChip(
            label: 'All',
            selected: _filter == 'all',
            onTap: () => setState(() => _filter = 'all'),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'Debit',
            selected: _filter == 'debit',
            onTap: () => setState(() => _filter = 'debit'),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'Credit',
            selected: _filter == 'credit',
            onTap: () => setState(() => _filter = 'credit'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final entries = _visible;

    return Column(
      children: [
        _buildTotals(_ledger!),
        _buildFilters(),
        Expanded(
          child: entries.isEmpty
              ? const Center(child: Text('No entries found'))
              : ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: entries.length,
            itemBuilder: (_, index) => _EntryTile(entry: entries[index]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Debit / Credit'),
            Text(
              widget.customerName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
      body: _buildBody(),
    );
  }
}

// Box at the top with a total
class _TotalBox extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _TotalBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatAmount(value),
              style: TextStyle(
                fontSize: 22,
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

// One line: red for debit, green for credit, blue for the opening balance
class _EntryTile extends StatelessWidget {
  final LedgerEntry entry;

  const _EntryTile({required this.entry});

  // "cash" -> "Cash"
  String get _method {
    final text = entry.paymentMethod;
    if (text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    final String label;

    if (entry.isOpening) {
      color = _openingColor;
      icon = Icons.account_balance_wallet_outlined;
      label = 'Opening';
    } else if (entry.isDebit) {
      color = _debitColor;
      icon = Icons.arrow_upward_rounded;
      label = 'Debit';
    } else {
      color = _creditColor;
      icon = Icons.arrow_downward_rounded;
      label = 'Credit';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),

          // Left: description, date, reference and payment method
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (entry.date.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    longDateText(entry.date),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
                if (entry.reference.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    entry.reference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
                if (_method.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _method,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right: amount, Debit / Credit label and the running balance
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatAmount(entry.amount),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Bal: ${formatAmount(entry.balance)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}