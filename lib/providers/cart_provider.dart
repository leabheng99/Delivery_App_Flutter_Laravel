import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/food_model.dart';

class CartState {
  final List<CartItem> items;
  final double deliveryFee;

  CartState({
    required this.items,
    this.deliveryFee = 2.00, // Default delivery fee
  });

  double get subtotal {
    return items.fold(0, (total, item) => total + item.totalPrice);
  }

  double get total {
    return subtotal > 0 ? subtotal + deliveryFee : 0;
  }

  CartState copyWith({
    List<CartItem>? items,
    double? deliveryFee,
  }) {
    return CartState(
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: []));

  void addItem(Food food, int quantity) {
    final currentItems = List<CartItem>.from(state.items);
    final existingIndex = currentItems.indexWhere((item) => item.food.id == food.id);

    if (existingIndex >= 0) {
      int newQuantity = currentItems[existingIndex].quantity + quantity;
      if (newQuantity > food.stockQty) {
        newQuantity = food.stockQty;
      }
      currentItems[existingIndex].quantity = newQuantity;
    } else {
      int initialQuantity = quantity;
      if (initialQuantity > food.stockQty) {
        initialQuantity = food.stockQty;
      }
      if (initialQuantity > 0) {
        currentItems.add(CartItem(food: food, quantity: initialQuantity));
      }
    }

    state = state.copyWith(items: currentItems);
  }

  void removeItem(String foodId) {
    final currentItems = List<CartItem>.from(state.items);
    currentItems.removeWhere((item) => item.food.id == foodId);
    state = state.copyWith(items: currentItems);
  }

  void updateQuantity(String foodId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(foodId);
      return;
    }
    final currentItems = List<CartItem>.from(state.items);
    final existingIndex = currentItems.indexWhere((item) => item.food.id == foodId);

    if (existingIndex >= 0) {
      if (newQuantity > currentItems[existingIndex].food.stockQty) {
        newQuantity = currentItems[existingIndex].food.stockQty;
      }
      currentItems[existingIndex].quantity = newQuantity;
      state = state.copyWith(items: currentItems);
    }
  }

  void clearCart() {
    state = state.copyWith(items: []);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});
