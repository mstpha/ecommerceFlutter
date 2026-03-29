import 'package:ecommerce/authentication/auth_service.dart';
import 'package:ecommerce/models/product_model.dart';
import 'package:ecommerce/pages/cart_screen.dart';
import 'package:ecommerce/pages/checkout_screen.dart';
import 'package:ecommerce/pages/login_page.dart';
import 'package:ecommerce/pages/product_details.dart';
import 'package:ecommerce/pages/profile_screen.dart';
import 'package:ecommerce/pages/register_page.dart';
import 'package:ecommerce/pages/shop_page.dart';
import 'package:ecommerce/pages/verify_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Check if user already has a saved session
  final authService = AuthService();
  final isAuthenticated = await authService.maintainSession();

  runApp(MyApp(isAuthenticated: isAuthenticated));
}

class MyApp extends StatelessWidget {
  final bool isAuthenticated;
  const MyApp({super.key, required this.isAuthenticated});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecommerce',
      debugShowCheckedModeBanner: false,

      // Start on shop if logged in, login if not
      initialRoute: isAuthenticated ? '/shop' : '/login',

      // Simple routes — no data needed
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/shop': (context) => const ShopScreen(),
        '/cart': (context) => const CartScreen(),
        '/profile': (context) => const ProfileScreen(),
      },

      // Routes that need data passed to them
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/verify-email':
            final email = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => VerifyEmailScreen(email: email),
            );
          case '/product-detail':
            final product = settings.arguments as Product;
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            );
          case '/checkout':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                items: List<Map<String, dynamic>>.from(args['items']),
                isBuyNow: args['isBuyNow'] as bool,
              ),
            );
          default:
            return null;
        }
      },
    );
  }
}