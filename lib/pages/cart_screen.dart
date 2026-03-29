import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cartService = CartService();
  List<CartItem> _cartItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    try {
      final items = await _cartService.getCartItems();
      setState(() {
        _cartItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeItem(int cartItemId) async {
    await _cartService.removeFromCart(cartItemId);
    await _loadCart();
  }

  Future<void> _clearCart() async {
    await _cartService.clearCart();
    await _loadCart();
  }

  Future<void> _updateQuantity(int cartItemId, int quantity) async {
    await _cartService.updateQuantity(cartItemId, quantity);
    await _loadCart();
  }

  double get _total => _cartItems.fold(
      0, (sum, item) => sum + item.product.price * item.quantity);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('My Cart',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_cartItems.isNotEmpty)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: const Color(0xFF1E1E1E),
                    title: const Text('Clear cart',
                        style: TextStyle(color: Colors.white)),
                    content: const Text(
                        'Remove all items from cart?',
                        style: TextStyle(color: Colors.grey)),
                    actions: [
                      TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text('Cancel',
                              style: TextStyle(
                                  color: Colors.grey))),
                      TextButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text('Clear',
                              style:
                                  TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) await _clearCart();
              },
              child: const Text('Clear all',
                  style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                  color: Color(0xFF6C63FF)))
          : _cartItems.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          color: Colors.grey, size: 64),
                      SizedBox(height: 16),
                      Text('Your cart is empty',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                )
              : Column(
                  children: [

                    // Cart items list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _cartItems.length,
                        itemBuilder: (context, index) {
                          final item = _cartItems[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E1E),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [

                                // Image
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A2A),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: item.product.imageUrl != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.network(
                                            item.product.imageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                    Icons.devices,
                                                    color: Colors.grey),
                                          ),
                                        )
                                      : const Icon(Icons.devices,
                                          color: Colors.grey),
                                ),
                                const SizedBox(width: 12),

                                // Name + price
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight:
                                                FontWeight.w600),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '\$${item.product.price.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            color: Color(0xFF6C63FF),
                                            fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),

                                // Quantity controls
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _updateQuantity(
                                          item.cartItemId,
                                          item.quantity - 1),
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color:
                                              const Color(0xFF2A2A2A),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Icon(Icons.remove,
                                            color: Colors.white,
                                            size: 16),
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 10),
                                      child: Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _updateQuantity(
                                          item.cartItemId,
                                          item.quantity + 1),
                                      child: Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color:
                                              const Color(0xFF2A2A2A),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Icon(Icons.add,
                                            color: Colors.white,
                                            size: 16),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 8),

                                // Remove button
                                GestureDetector(
                                  onTap: () =>
                                      _removeItem(item.cartItemId),
                                  child: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                      size: 20),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Bottom total + checkout
                    Container(
                      padding: const EdgeInsets.all(20),
                      color: const Color(0xFF1E1E1E),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              Text(
                                '\$${_total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                    color: Color(0xFF6C63FF),
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                context.push('/checkout', extra: {
                                  'items': _cartItems
                                      .map((item) => {
                                            'product': item.product,
                                            'quantity': item.quantity,
                                            'cartItemId':
                                                item.cartItemId,
                                          })
                                      .toList(),
                                  'isBuyNow': false,
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10)),
                              ),
                              child: const Text('Checkout',
                                  style: TextStyle(fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}