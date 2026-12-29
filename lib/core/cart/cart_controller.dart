import 'package:flutter/foundation.dart';
import '../../models/product_model.dart';
import '../../models/customer_model.dart';
import '../../models/booker_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem(this.product, this.quantity);

  // Price of this line (price × quantity)
  double get total => product.price * quantity;
}

class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  // Number of different products in the cart
  int get count => _items.length;
  // Quantity of a product in the cart (0 = not in the cart)
  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;
  // Bill total for everything in the cart
  double get totalPrice =>
      _items.values.fold<double>(0, (sum, item) => sum + item.total);

  // Adds the product, or sets its quantity if it is already in the cart
  void add(ProductModel product, int quantity) {
    _items[product.id] = CartItem(product, quantity);
    notifyListeners();
  }

  CustomerModel? _customer;

// The customer this cart is for (null until one is selected)
  CustomerModel? get customer => _customer;

  void setCustomer(CustomerModel? customer) {
    _customer = customer;
    notifyListeners();
  }
  BookerModel? _booker;

  // The booker this order is made for (only the owner selects one)
  BookerModel? get booker => _booker;

  void setBooker(BookerModel? booker) {
    _booker = booker;
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _customer = null;
    _booker = null;
    notifyListeners();
  }
}

// The one cart used by the whole app
final cartController = CartController();