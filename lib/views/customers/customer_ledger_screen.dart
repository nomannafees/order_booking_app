import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../models/ledger_entry_model.dart';
import '../../services/ledger_service.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/error_view.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/payment_sheet.dart';
import '../../core/storage/token_storage.dart';
import '../../widgets/booker_picker_sheet.dart';

import 'dart:async';

import '../../widgets/skeletons.dart';

const _debitColor = AppColors.error; // red
const _creditColor = AppColors.primary; // green
const _openingColor = Color(0xFF3B82F6); // blue

class CustomerLedgerScreen extends StatefulWidget {
  final String customerId;
  final String customerName;
  final bool canAddPayment;

  const CustomerLedgerScreen({
    super.key,
    required this.customerId,
    required this.customerName,
    this.canAddPayment = true,

  });

  @override
  State<CustomerLedgerScreen> createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends State<CustomerLedgerScreen> {
  final _scrollController = ScrollController();
  final List<LedgerEntry> _entries = [];
  CustomerLedger? _summary; // the totals from the latest first page

  int _nextPage = 1;
  bool _hasMore = true;
  int _requestId = 0; // a newer load makes older ones ignored

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _loadMoreFailed = false;
  String? _error;

  String _filter = 'all';

  DateTimeRange? _dateRange;

  String? get _fromDate =>
      _dateRange == null ? null : dateKey(_dateRange!.start);

  String? get _toDate => _dateRange == null ? null : dateKey(_dateRange!.end);

  String get _dateRangeText {
    if (_dateRange == null) return 'Date';

    return '${longDateText(_fromDate!)} - ${longDateText(_toDate!)}';
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFirstPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300 && !_loadMoreFailed) {
      _loadMore();
    }
  }

  // Start again from page 1 (shows the shimmer)
  void _reload() {
    setState(() {
      _isLoading = true;
      _error = null;
      _entries.clear();
      _nextPage = 1;
      _hasMore = true;
      _loadMoreFailed = false;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    _loadFirstPage();
  }

  void _setFilter(String value) {
    if (_filter == value) return;
    setState(() => _filter = value);
    _reload();
  }

  Future<void> _pickDate() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      helpText: 'Select date range',
      saveText: 'Apply',
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });

      _reload();
    }
  }

  void _clearDate() {
    setState(() {
      _dateRange = null;
    });

    _reload();
  }

  // Page 1. Also used by pull-to-refresh and after a payment.
  Future<void> _loadFirstPage() async {
    final requestId = ++_requestId;

    try {
      final page = await LedgerService().getLedgerPage(
        widget.customerId,
        1,
        fromDate: _fromDate,
        toDate: _toDate,
        type: _filter,
      );
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _summary = page.ledger;
        _entries
          ..clear()
          ..addAll(page.ledger.entries);
        _hasMore = page.hasMore;
        _nextPage = 2;
        _loadMoreFailed = false;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted || requestId != _requestId) return;
      _showLoadError(e.message);
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      _showLoadError('Could not load the transactions.');
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  // A failed refresh keeps the old lines and shows a message instead
  void _showLoadError(String message) {
    if (_entries.isNotEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } else {
      setState(() => _error = message);
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;

    final requestId = _requestId;
    setState(() {
      _isLoadingMore = true;
      _loadMoreFailed = false;
    });

    try {
      final page = await LedgerService().getLedgerPage(
        widget.customerId,
        _nextPage,
        fromDate: _fromDate,
        toDate: _toDate,
        type: _filter,
      );
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _entries.addAll(page.ledger.entries);
        _hasMore = page.hasMore && page.ledger.entries.isNotEmpty;
        _nextPage++;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _receivePayment() async {
    final isOwner = await TokenStorage.readRole() == 'owner';
    if (!mounted) return;

    String? bookerId;
    String? bookerName;

    if (isOwner) {
      // The owner must choose the booker first
      final booker = await showBookerPicker(context);
      if (booker == null || !mounted) return;
      bookerId = booker.id;
      bookerName = booker.name;
    } else {
      // A booker uses his own id, saved at login
      bookerId = await TokenStorage.readBookerID();
    }

    if (!mounted) return;
    if (bookerId == null || bookerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booker ID not found. Please login again.'),
        ),
      );
      return;
    }
    final id = bookerId;

    final saved = await showPaymentSheet(
      context,
      customerName: widget.customerName,
      bookerName: bookerName,
      onSubmit: (amount, note) => LedgerService().receivePayment(
        customerId: widget.customerId,
        bookerId: id,
        amount: amount,
        note: note,
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Payment received')));
      _loadFirstPage(); // refresh the totals and the first 20 lines
    }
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          // Date filter: a button, then the chosen date (x clears it)
          if (_dateRange == null)
            ActionChip(
              avatar: const Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              label: const Text('Date'),
              onPressed: _pickDate,
            )
          else
            InputChip(
              avatar: const Icon(
                Icons.calendar_month,
                size: 18,
                color: AppColors.primary,
              ),
              label: Text(_dateRangeText),
              onPressed: _pickDate,
              onDeleted: _clearDate,
            ),
          const SizedBox(width: 10),
          Container(width: 1, height: 24, color: Colors.grey.shade400),
          const SizedBox(width: 10),

          AppFilterChip(
            label: 'All',
            selected: _filter == 'all',
            onTap: () => _setFilter('all'),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'Debit',
            selected: _filter == 'debit',
            onTap: () => _setFilter('debit'),
          ),
          const SizedBox(width: 8),
          AppFilterChip(
            label: 'Credit',
            selected: _filter == 'credit',
            onTap: () => _setFilter('credit'),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    if (_isLoadingMore) return const LedgerMoreShimmer();

    if (_loadMoreFailed) {
      return TextButton(
        onPressed: _loadMore,
        child: const Text('Could not load more. Tap to retry'),
      );
    }
    return const SizedBox(height: 16);
  }

  Widget _buildList() {
    if (_isLoading) return const LedgerListShimmer();
    if (_error != null) return ErrorView(message: _error!, onRetry: _reload);

    if (_entries.isEmpty) {
      final isFiltered = _filter != 'all' || _dateRange != null;
      return EmptyStateView(
        icon: Icons.account_balance_wallet_outlined,
        title: isFiltered ? 'No entries found' : 'No entries yet',
        message: isFiltered
            ? 'Try a different date or filter.'
            : 'Debit and credit entries will show up here.',
        onRefresh: _loadFirstPage,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: _entries.length + (_hasMore ? 1 : 0),
        itemBuilder: (_, index) {
          if (index == _entries.length) return _buildFooter();
          return _EntryTile(entry: _entries[index]);
        },
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        if (_summary != null)
          _buildTotals(_summary!)
        else if (_isLoading)
          const LedgerTotalsShimmer(),
        _buildFilters(),
        Expanded(child: _buildList()),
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
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),

        actions: [
          if (widget.canAddPayment)
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 6, bottom: 6),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _receivePayment,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_card_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Payment',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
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
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
