import 'package:flutter/material.dart';
import '../core/network/api_exception.dart';
import '../models/booker_model.dart';
import '../services/booker_service.dart';

// Bottom sheet with the list of bookers. Returns the booker the owner taps.
Future<BookerModel?> showBookerPicker(BuildContext context) {
  return showModalBottomSheet<BookerModel>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _BookerPickerSheet(),
  );
}

class _BookerPickerSheet extends StatefulWidget {
  const _BookerPickerSheet();

  @override
  State<_BookerPickerSheet> createState() => _BookerPickerSheetState();
}

class _BookerPickerSheetState extends State<_BookerPickerSheet> {
  late Future<List<BookerModel>> _bookers;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _bookers = BookerService().getBookers();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        children: [
          const SizedBox(height: 16),
          const Text(
            'Select booker',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<List<BookerModel>>(
              future: _bookers,
              builder: (context, snapshot) {
                // 1. Loading
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2. Error: show the message and a retry button
                if (snapshot.hasError) {
                  final error = snapshot.error;
                  final message = error is ApiException
                      ? error.message
                      : 'Could not load the bookers.';
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message),
                        TextButton(
                          onPressed: () => setState(_load),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  );
                }

                // 3. The list
                final bookers = snapshot.data ?? [];
                if (bookers.isEmpty) {
                  return const Center(child: Text('No bookers found.'));
                }
                return ListView.separated(
                  itemCount: bookers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final booker = bookers[index];
                    return ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: Text(booker.name),
                      onTap: () => Navigator.pop(context, booker),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}