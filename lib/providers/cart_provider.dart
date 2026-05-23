import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../repositories/cart_repository.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider extends ChangeNotifier {
  final CartRepository _repository = CartRepository();
  List<CartItem> _items = [];
  String? _userId;

  List<CartItem> get items => _items;

  Future<void> updateUserId(String? userId) async {
    if (_userId == userId) return;
    _userId = userId;
    if (userId == null) {
      _items = [];
      notifyListeners();
    } else {
      await _loadItems(userId);
    }
  }

  Future<void> _loadItems(String userId) async {
    _items = await _repository.getItems(userId);
    notifyListeners();
  }

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  void addToCart(Product product) async {
    if (_userId == null) return;
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
      await _repository.updateQuantity(_userId!, product.id, _items[existingIndex].quantity);
    } else {
      _items.add(CartItem(product: product));
      await _repository.addItem(_userId!, product, 1);
    }
    notifyListeners();
  }

  void removeFromCart(String productId) async {
    if (_userId == null) return;
    _items.removeWhere((item) => item.product.id == productId);
    await _repository.removeItem(_userId!, productId);
    notifyListeners();
  }

  void increaseQuantity(String productId) async {
    if (_userId == null) return;
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      await _repository.updateQuantity(_userId!, productId, _items[index].quantity);
      notifyListeners();
    }
  }

  void decreaseQuantity(String productId) async {
    if (_userId == null) return;
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
        await _repository.updateQuantity(_userId!, productId, _items[index].quantity);
      } else {
        _items.removeAt(index);
        await _repository.removeItem(_userId!, productId);
      }
      notifyListeners();
    }
  }

  void clearCart() async {
    if (_userId == null) return;
    _items.clear();
    await _repository.clearCart(_userId!);
    notifyListeners();
  }
}