import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'gradient_button.dart';

Future<int?> showQuantitySheet(
    BuildContext context, {
      required String title,
      required int current,
    }) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true, // lets the sheet move above the keyboard
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _QuantitySheet(title: title, current: current),
  );
}

class _QuantitySheet extends StatefulWidget {
  final String title;
  final int current;

  const _QuantitySheet({required this.title, required this.current});

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.current}');
    // Select the current number so typing replaces it
    _controller.selection =
        TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final quantity = int.tryParse(_controller.text);

    if (quantity == null || quantity < 1) {
      setState(() => _error = 'Enter a quantity of 1 or more');
      return;
    }
    Navigator.pop(context, quantity); // sends the number back
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the sheet above the keyboard
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly, // numbers only
              LengthLimitingTextInputFormatter(6),
            ],
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: 'Quantity',
              hintText: 'Enter quantity',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(text: 'Update', onPressed: _submit),
        ],
      ),
    );
  }
}