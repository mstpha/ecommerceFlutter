import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/cart_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;
  final _cartService = CartService();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  List<CartItem> _cartItems = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _saveMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final profile = await _supabase.from('profiles').select().eq('id', userId).single();
      final cartItems = await _cartService.getCartItems();
      setState(() {
        _nameController.text = profile['full_name'] ?? '';
        _phoneController.text = profile['phone_number'] ?? '';
        _addressController.text = profile['address'] ?? '';
        _cartItems = cartItems;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    setState(() { _isSaving = true; _saveMessage = null; });
    try {
      await _supabase.from('profiles').update({
        'full_name': _nameController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
      }).eq('id', _supabase.auth.currentUser!.id);
      setState(() => _saveMessage = 'Saved successfully!');
    } catch (e) {
      setState(() => _saveMessage = 'Failed to save.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _removeCartItem(int id) async {
    await _cartService.removeFromCart(id);
    _loadData();
  }

  Future<void> _clearCart() async {
    await _cartService.clearCart();
    _loadData();
  }

  Future<void> _logout() async {
    await _supabase.auth.signOut();
    if (mounted) context.go('/login');
  }

  double get _cartTotal =>
      _cartItems.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _logout,
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── Profile card ──
                  _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email (not editable)
                      Text('Email', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(_supabase.auth.currentUser?.email ?? '-',
                          style: const TextStyle(color: Colors.white)),
                      const SizedBox(height: 16),

                      // Editable fields
                      _field('Full name', _nameController),
                      _field('Phone number', _phoneController, type: TextInputType.phone),
                      _field('Address', _addressController, lines: 2),

                      // Save message
                      if (_saveMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(_saveMessage!,
                            style: TextStyle(
                                color: _saveMessage!.contains('success')
                                    ? Colors.green
                                    : Colors.red)),
                      ],
                      const SizedBox(height: 16),

                      // Save button
                      _button('Save changes', _isSaving ? null : _saveProfile),
                    ],
                  )),
                  const SizedBox(height: 24),

                  // ── Cart section ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('My Cart (${_cartItems.length})',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      if (_cartItems.isNotEmpty)
                        TextButton(
                          onPressed: _clearCart,
                          child: const Text('Clear all', style: TextStyle(color: Colors.red)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (_cartItems.isEmpty)
                    const Text('Your cart is empty', style: TextStyle(color: Colors.grey))
                  else ...[
                    ..._cartItems.map((item) => _card(
                          Row(children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name,
                                      style: const TextStyle(color: Colors.white)),
                                  Text(
                                      'x${item.quantity}  •  \$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                                      style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _removeCartItem(item.cartItemId),
                              child: const Icon(Icons.delete_outline, color: Colors.red),
                            ),
                          ]),
                        )),

                    // Total
                    _card(Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text('\$${_cartTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Color(0xFF6C63FF),
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ],
                    )),
                    const SizedBox(height: 8),

                    // Checkout button
                    _button('Checkout all', () {
                      context.push('/checkout', extra: {
                        'items': _cartItems
                            .map((item) => {
                                  'product': item.product,
                                  'quantity': item.quantity,
                                  'cartItemId': item.cartItemId,
                                })
                            .toList(),
                        'isBuyNow': false,
                      });
                    }),
                  ],
                ],
              ),
            ),
    );
  }

  // Reusable card container
  Widget _card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      );

  // Reusable labeled text field
  Widget _field(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text, int lines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          keyboardType: type,
          maxLines: lines,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF2A2A2A),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF6C63FF))),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  // Reusable button
  Widget _button(String label, VoidCallback? onPressed) => SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: onPressed == null
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(label, style: const TextStyle(fontSize: 15)),
        ),
      );
}