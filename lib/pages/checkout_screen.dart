import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/cart_service.dart';
import '../models/product_model.dart';

class CheckoutScreen extends StatefulWidget {
  // Items passed from cart or buy now
  final List<Map<String, dynamic>> items;
  final bool isBuyNow;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.isBuyNow,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cartService = CartService();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  double get _total => widget.items.fold(0, (sum, item) {
        final product = item['product'] as Product;
        final quantity = item['quantity'] as int;
        return sum + product.price * quantity;
      });

  Future<void> _confirmOrder() async {
    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Clear cart if this was a full cart checkout
      if (!widget.isBuyNow) {
        await _cartService.clearCart();
      }

      if (mounted) {
        // Go back to products with success message
        context.go('/shop');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order confirmed! Thank you for your purchase.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Checkout',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Order summary
            const Text('Order summary',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // List of items being bought
            ...widget.items.map((item) {
              final product = item['product'] as Product;
              final quantity = item['quantity'] as int;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(product.name,
                          style: const TextStyle(color: Colors.white)),
                    ),
                    Text('x$quantity',
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(width: 12),
                    Text(
                      '\$${(product.price * quantity).toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 8),

            // Total
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  Text(
                    '\$${_total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Delivery details form
            const Text('Delivery details',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            if (_errorMessage != null) ...[
              Text(_errorMessage!,
                  style:
                      const TextStyle(color: Colors.red, fontSize: 14)),
              const SizedBox(height: 12),
            ],

            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _inputStyle('Full name'),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _addressController,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: _inputStyle('Delivery address'),
            ),
            const SizedBox(height: 32),

            // Confirm order button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white)
                    : const Text('Confirm order',
                        style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFF1E1E1E),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF6C63FF)),
      ),
    );
  }
}