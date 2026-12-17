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
  List<LedgerEntry> _entries = [];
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
      final entries = await LedgerService().getEntries(widget.customerId);
      if (!mounted) return;
      setState(() => _entries = entries);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the entries.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // The entries that match the selected filter
  List<LedgerEntry> get _visible {
    if (_filter == 'debit') return _entries.where((e) => e.isDebit).toList();
    if (_filter == 'credit') return _entries.where((e) => !e.isDebit).toList();
    return _entries;
  }

  double get _totalDebit => _entries
      .where((e) => e.isDebit)
      .fold<double>(0, (sum, e) => sum + e.amount);

  double get _totalCredit => _entries
      .where((e) => !e.isDebit)
      .fold<double>(0, (sum, e) => sum + e.amount);

  Widget _buildTotals() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: _TotalBox(
              label: 'Total debit',
              value: _totalDebit,
              color: _debitColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _TotalBox(
              label: 'Total credit',
              value: _totalCredit,
              color: _creditColor,
            ),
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
        _buildTotals(),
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

// Small box at the top with a total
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
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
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

// One entry: red tile for debit, green tile for credit
class _EntryTile extends StatelessWidget {
  final LedgerEntry entry;

  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = entry.isDebit ? _debitColor : _creditColor;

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
            child: Icon(
              entry.isDebit
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateTimeText(entry.dateTime),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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
                entry.isDebit ? 'Debit' : 'Credit',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}