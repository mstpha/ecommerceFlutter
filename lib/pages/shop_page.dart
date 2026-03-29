import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _productService = ProductService();
  final _searchController = TextEditingController();

  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<String> _categories = ['All'];

  String _selectedCategory = 'All';
  double _maxPrice = 3000;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await _productService.getProducts();
      final cats = products.map((p) => p.category).toSet().toList()..sort();
      setState(() {
        _allProducts = products;
        _filteredProducts = products;
        _categories = ['All', ...cats];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        final matchesSearch = query.isEmpty ||
            p.name.toLowerCase().contains(query) ||
            p.brand.toLowerCase().contains(query);
        final matchesCategory =
            _selectedCategory == 'All' || p.category == _selectedCategory;
        final matchesPrice = p.price <= _maxPrice;
        return matchesSearch && matchesCategory && matchesPrice;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Shop', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context,'/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context,'/profile'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search bar
                      _searchBar(),
                      const SizedBox(height: 12),

                      // Category chips
                      _categoryChips(),
                      const SizedBox(height: 12),

                      // Price slider
                      _priceSlider(),
                    ],
                  ),
                ),

                // Results count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${_filteredProducts.length} products',
                        style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),

                // Product list
                Expanded(
                  child: _filteredProducts.isEmpty
                      ? const Center(
                          child: Text('No products found',
                              style: TextStyle(color: Colors.grey)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = _filteredProducts[index];
                            return GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/product-detail', arguments: product),
                              child: _ProductCard(product: product),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  // Search bar widget
  Widget _searchBar() => TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) => _applyFilters(),
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF1E1E1E),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );

  // Horizontal scrollable category chips
  Widget _categoryChips() => SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final cat = _categories[index];
            final isSelected = cat == _selectedCategory;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCategory = cat);
                _applyFilters();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF6C63FF)
                      : const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(cat,
                    style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey,
                        fontSize: 13)),
              ),
            );
          },
        ),
      );

  // Price range slider
  Widget _priceSlider() => Row(
        children: [
          const Text('Max price:',
              style: TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(
            child: Slider(
              value: _maxPrice,
              min: 0,
              max: 3000,
              divisions: 30,
              activeColor: const Color(0xFF6C63FF),
              inactiveColor: const Color(0xFF1E1E1E),
              onChanged: (value) {
                setState(() => _maxPrice = value);
                _applyFilters();
              },
            ),
          ),
          Text('\$${_maxPrice.toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.white, fontSize: 13)),
        ],
      );
}

// Product card widget
class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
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
          _productImage(),
          const SizedBox(width: 12),

          // Name, brand, category
          Expanded(child: _productInfo()),

          // Price + stock
          _productPrice(),
        ],
      ),
    );
  }

  Widget _productImage() => Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: product.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(product.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.image_not_supported, color: Colors.grey)),
              )
            : const Icon(Icons.devices, color: Colors.grey, size: 36),
      );

  Widget _productInfo() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(product.brand,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha:0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(product.category,
                style: const TextStyle(color: Color(0xFF6C63FF), fontSize: 11)),
          ),
        ],
      );

  Widget _productPrice() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                  color: Color(0xFF6C63FF),
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${product.stock} in stock',
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      );
}