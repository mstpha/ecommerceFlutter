import 'package:ecommerce/models/product_model.dart';
import 'package:ecommerce/pages/cart_screen.dart';
import 'package:ecommerce/pages/checkout_screen.dart';
import 'package:ecommerce/pages/profile_screen.dart';
import 'package:ecommerce/pages/register_page.dart';
import 'package:ecommerce/pages/verify_email_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:ecommerce/pages/shop_page.dart';
import 'package:ecommerce/pages/login_page.dart';
import 'package:ecommerce/pages/product_details.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/verifyemail',
      builder: (context, state) {
        final email = state.extra as String? ?? "email";
        return VerifyEmailScreen(email: email);
      },
    ),
    GoRoute(path: '/shop', builder: (context, state) => const ShopScreen()),
    GoRoute(
      path: '/product-detail',
      builder: (context, state) {
        final product = state.extra as Product;
        return ProductDetailScreen(product: product);
      },
    ),
    GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
    GoRoute(
      path: '/checkout',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return CheckoutScreen(
          items: List<Map<String, dynamic>>.from(extra['items']),
          isBuyNow: extra['isBuyNow'] as bool,
        );
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
