import 'package:flutter/material.dart';
import '../../models/customer_model.dart';
import '../../views/customers/customer_detail_screen.dart';
import '../../views/home/home_screen.dart';
import '../storage/token_storage.dart';

// Customers go to their own details page, everyone else to Home
Future<Widget> buildStartScreen() async {
  final role = await TokenStorage.readRole();

  if (role == 'customer') {
    final id = await TokenStorage.readCustomerID();
    if (id != null && id.isNotEmpty) {
      return CustomerDetailScreen(
        isSelfView: true,
        customer: CustomerModel(
          id: id,
          code: '',
          name: '',
          phone: '',
          area: '',
          address: '',
          openingBalance: '0',
        ),
      );
    }
  }
  return const HomeScreen();
}