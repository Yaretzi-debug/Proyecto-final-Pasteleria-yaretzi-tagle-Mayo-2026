import 'package:flutter/material.dart';

class CartItem {
  final String productoId;
  final String nombre;
  final double precioUnitario; // stored in cents (e.g., 10.50 as 1050)
  int cantidad;
  final String imagenUrl;
  String? personalizacion;

  CartItem({
    required this.productoId,
    required this.nombre,
    required this.precioUnitario,
    required this.cantidad,
    required this.imagenUrl,
    this.personalizacion,
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => [..._items];

  int get itemCount => _items.fold(0, (sum, item) => sum + item.cantidad);

  double get total => _items.fold(0.0, (sum, item) => sum + (item.precioUnitario * item.cantidad)) / 100;

  void addItem(CartItem item) {
    final index = _items.indexWhere((i) => i.productoId == item.productoId);
    if (index >= 0) {
      _items[index].cantidad++;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.productoId == productId);
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    if (quantity < 1) return;
    final index = _items.indexWhere((i) => i.productoId == productId);
    if (index >= 0) {
      _items[index].cantidad = quantity;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
