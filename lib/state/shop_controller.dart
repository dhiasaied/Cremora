import 'package:flutter/foundation.dart';

import '../data/models.dart';

/// Cart, favourites and order history for the guest.
class ShopController extends ChangeNotifier {
  static const serviceFee = 0.50;

  final List<CartLine> _cart = [];
  final List<Creation> _favourites = [];
  final List<Order> _orders = [];
  int _seq = 0;
  String _guestName = 'Guest';

  String get guestName => _guestName;

  void setGuestName(String name) {
    if (name.trim().isEmpty) return;
    _guestName = name.trim();
    notifyListeners();
  }

  List<CartLine> get cart => List.unmodifiable(_cart);
  List<Creation> get favourites => List.unmodifiable(_favourites);
  List<Order> get orders => List.unmodifiable(_orders.reversed);

  int get cartCount => _cart.fold(0, (s, l) => s + l.quantity);
  double get subtotal => _cart.fold(0, (s, l) => s + l.total);
  double get fee => _cart.isEmpty ? 0 : serviceFee;
  double get total => subtotal + fee;

  // ── Cart ────────────────────────────────────────────────────────────────
  void addToCart(Creation c, {int quantity = 1}) {
    final existing =
        _cart.where((l) => l.creation.signature == c.signature).firstOrNull;
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _cart.add(CartLine(id: 'L${++_seq}', creation: c, quantity: quantity));
    }
    notifyListeners();
  }

  void changeQuantity(CartLine line, int delta) {
    line.quantity += delta;
    if (line.quantity <= 0) _cart.remove(line);
    notifyListeners();
  }

  CartLine? removeLine(CartLine line) {
    final i = _cart.indexOf(line);
    if (i < 0) return null;
    _cart.removeAt(i);
    notifyListeners();
    return line;
  }

  void restoreLine(CartLine line) {
    _cart.add(line);
    notifyListeners();
  }

  Order placeOrder() {
    final order = Order(
      id: 'CR-${(4200 + _orders.length * 7 + _seq).toString()}',
      lines: _cart
          .map((l) => CartLine(id: l.id, creation: l.creation, quantity: l.quantity))
          .toList(),
      total: total,
      placedAt: DateTime.now(),
      pickupName: guestName,
    );
    _orders.add(order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  // ── Favourites ──────────────────────────────────────────────────────────
  bool isFavourite(Creation c) =>
      _favourites.any((f) => f.signature == c.signature);

  /// Returns true when the creation is now a favourite.
  bool toggleFavourite(Creation c) {
    final i = _favourites.indexWhere((f) => f.signature == c.signature);
    if (i >= 0) {
      _favourites.removeAt(i);
      notifyListeners();
      return false;
    }
    _favourites.insert(0, c);
    notifyListeners();
    return true;
  }
}
