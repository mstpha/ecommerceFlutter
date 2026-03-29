import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class ProductService {
  final _supabase = Supabase.instance.client;

  // Fetch all products from Supabase
  Future<List<Product>> getProducts() async {
    final response = await _supabase
        .from('products')
        .select()
        .order('name');

    // Convert each row into a Product object
    return (response as List)
        .map((row) => Product.fromMap(row))
        .toList();
  }
}