import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final _supabase = Supabase.instance.client;

  Future<bool> maintainSession() async {
    final session = _supabase.auth.currentSession;
    return session != null;
  }


  // Login
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Register
  Future<AuthResponse> register({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  // Logout
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // Current user
  User? get currentUser => _supabase.auth.currentUser;

  // Check if email is confirmed
  bool get isEmailConfirmed =>
      _supabase.auth.currentUser?.emailConfirmedAt != null;
}