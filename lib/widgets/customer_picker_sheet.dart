import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../views/customers/customers_screen.dart';

Future<CustomerModel?> showCustomerPicker(BuildContext context) {
  return showModalBottomSheet<CustomerModel>(
    context: context,
    isScrollControlled: true, // lets the sheet be tall and rise above the keyboard
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _CustomerPickerSheet(),
  );
}

class _CustomerPickerSheet extends StatefulWidget {
  const _CustomerPickerSheet();

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  final _search = ValueNotifier<String>('');

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom), // above keyboard
      child: SizedBox(
        height: media.size.height * 0.85,
        child: Column(
          children: [
            // Small handle at the top
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Select customer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                onChanged: (value) => _search.value = value,
                decoration: const InputDecoration(
                  hintText: 'Search customers...',
                  prefixIcon: Icon(Icons.search),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ),

            // The same paginated list as the Customers tab
            Expanded(
              child: CustomersScreen(
                searchQuery: _search,
                onCustomerTap: (customer) => Navigator.pop(context, customer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}