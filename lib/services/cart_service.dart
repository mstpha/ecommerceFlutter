import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

// Represents a cart item joined with its product data
class CartItem {
  final int cartItemId;
  final int quantity;
  final Product product;

  CartItem({
    required this.cartItemId,
    required this.quantity,
    required this.product,
  });
}

class CartService {
  final _supabase = Supabase.instance.client;

  String get _userId => _supabase.auth.currentUser!.id;

  Future<List<CartItem>> getCartItems() async {
    final response = await _supabase
        .from('cart_items')
        .select('id, quantity, products(*)')
        .eq('user_id', _userId);

    return (response as List).map((row) {
      return CartItem(
        cartItemId: row['id'],
        quantity: row['quantity'],
        product: Product.fromMap(row['products']),
      );
    }).toList();
  }

  // Add product to cart — if already exists, increase quantity
  Future<void> addToCart(int productId) async {
    // Check if product already in cart
    final existing = await _supabase
        .from('cart_items')
        .select()
        .eq('user_id', _userId)
        .eq('product_id', productId)
        .maybeSingle();

    if (existing != null) {
      // Already in cart — increase quantity
      await _supabase
          .from('cart_items')
          .update({'quantity': existing['quantity'] + 1})
          .eq('id', existing['id']);
    } else {
      // Not in cart — add new row
      await _supabase.from('cart_items').insert({
        'user_id': _userId,
        'product_id': productId,
        'quantity': 1,
      });
    }
  }

  // Remove one product from cart
  Future<void> removeFromCart(int cartItemId) async {
    await _supabase
        .from('cart_items')
        .delete()
        .eq('id', cartItemId);
  }

  // Clear entire cart
  Future<void> clearCart() async {
    await _supabase
        .from('cart_items')
        .delete()
        .eq('user_id', _userId);
  }


Future<void> setQuantity(int cartItemId, int quantity) async {
  if (quantity <= 0) {
    await removeFromCart(cartItemId);
  } else {
    await _supabase
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('id', cartItemId);
  }
}


Future<void> updateQuantity(int cartItemId, int quantity) async {
  if (quantity <= 0) {
    await removeFromCart(cartItemId);
  } else {
    final existingQuantity = await _supabase
        .from('cart_items')
        .select('quantity')
        .eq('id', cartItemId)
        .single();

    final newQuantity = existingQuantity['quantity'] + quantity;

    await _supabase
        .from('cart_items')
        .update({'quantity': newQuantity})
        .eq('id', cartItemId);
  }
}
}