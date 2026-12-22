import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gradient_button.dart';
import '../core/network/api_exception.dart';
import '../core/utils/formatters.dart';
import 'confirm_dialog.dart';

// Opens the sheet. Returns true when the payment was saved.
Future<bool?> showPaymentSheet(
    BuildContext context, {
      required String customerName,
      String? bookerName,
      required Future<void> Function(double amount, String note) onSubmit,
    }) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _PaymentSheet(
      customerName: customerName,
      bookerName: bookerName,
      onSubmit: onSubmit,
    ),
  );
}

class _PaymentSheet extends StatefulWidget {
  final String customerName;
  final String? bookerName;
  final Future<void> Function(double amount, String note) onSubmit;

  const _PaymentSheet({
    required this.customerName,
    required this.bookerName,
    required this.onSubmit,
  });

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _error;
  String? _serverError; // error that came from the API
  bool _loading = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text.trim());

    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount greater than 0');
      return;
    }

    final confirmed = await showConfirmDialog(
      context,
      title: 'Receive payment?',
      message: 'Customer: ${widget.customerName}\n'
          '${widget.bookerName != null ? 'Booker: ${widget.bookerName}\n' : ''}'
          'Amount: ${formatAmount(amount)}',
      confirmText: 'Receive',
      icon: Icons.payments_outlined,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _loading = true;
      _serverError = null;
    });

    try {
      await widget.onSubmit(amount, _note.text.trim());
      if (mounted) Navigator.pop(context, true); // saved
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _serverError =
        e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _serverError = 'Could not save the payment. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // keeps the sheet above the keyboard
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // small handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Receive payment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                widget.bookerName == null
                    ? widget.customerName
                    : '${widget.customerName}  •  Booker: ${widget.bookerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  // digits with up to 2 decimals
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'Payment amount',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  prefixIcon: Icon(Icons.edit_note_outlined),
                ),
              ),
              if (_serverError != null) ...[
                const SizedBox(height: 12),
                Text(_serverError!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              GradientButton(
                text: 'Receive payment',
                onPressed: _submit,
                isLoading: _loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
