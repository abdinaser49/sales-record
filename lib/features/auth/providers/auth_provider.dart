import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_config.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthState {
  final User? user;
  final bool isLoading;
  final bool isAdmin;
  final String? error;

  AuthState({this.user, this.isLoading = false, this.isAdmin = false, this.error});

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isAdmin,
    String? error,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isAdmin: isAdmin ?? this.isAdmin,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  static const String adminEmail = "admin@salesrecord.com";

  AuthNotifier() : super(AuthState()) {
    _init();
  }

  void _init() {
    final session = SupabaseConfig.client.auth.currentSession;
    if (session != null) {
      state = state.copyWith(
        user: session.user,
        isAdmin: session.user.email == adminEmail,
      );
    }

    SupabaseConfig.client.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      state = state.copyWith(
        user: user,
        clearUser: user == null,
        isAdmin: user?.email == adminEmail,
      );
    });
  }

  Future<void> signUp(String email, String password, {Map<String, dynamic>? data}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await SupabaseConfig.client.auth.signUp(
        email: email,
        password: password,
        data: data,
      );
      if (response.session != null) {
        state = state.copyWith(
          user: response.user,
          isAdmin: response.user?.email == adminEmail,
        );
      } else {
        state = state.copyWith(clearUser: true);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
    }
  }

  Future<void> verifyOTP(String email, String token, OtpType type) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await SupabaseConfig.client.auth.verifyOTP(
        email: email,
        token: token,
        type: type,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
    }
  }

  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await SupabaseConfig.client.auth.resetPasswordForEmail(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
    }
  }

  Future<void> updatePassword(String newPassword) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await SupabaseConfig.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
    }
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final response = await SupabaseConfig.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        state = state.copyWith(
          isLoading: false,
          user: response.user,
          isAdmin: response.user?.email == adminEmail,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
    }
  }

  Future<void> updateUsername(String newUsername) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await SupabaseConfig.client.auth.updateUser(
        UserAttributes(data: {'username': newUsername}),
      );
      if (response.user != null) {
        state = state.copyWith(user: response.user);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String businessName,
    required String phone,
    required String location,
    required String businessType,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await SupabaseConfig.client.auth.updateUser(
        UserAttributes(
          data: {
            'username': businessName,
            'first_name': firstName,
            'last_name': lastName,
            'business_name': businessName,
            'phone': phone,
            'location': location,
            'business_type': businessType,
            'notes': notes,
          },
        ),
      );
      if (response.user != null) {
        state = state.copyWith(user: response.user);
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _handleError(e));
      rethrow;
    }
  }

  String _handleError(dynamic e) {
    if (e is AuthException) {
      final message = e.message;
      if (message.contains('User already registered')) {
        return 'This email is already registered. Please use a different email or sign in.';
      }
      if (message.contains('Invalid login credentials')) {
        return 'Incorrect email or password. Please check your credentials.';
      }
      if (message.contains('Password should be at least')) {
        return 'Password must be at least 6 characters long.';
      }
      if (message.contains('Email not confirmed')) {
        return 'Email not confirmed. Please check your inbox for the verification code.';
      }
      if (message.contains('duplicate key value') || message.contains('already exists')) {
        if (message.toLowerCase().contains('phone')) {
          return 'This phone number is already registered. Please use a different number.';
        } else if (message.toLowerCase().contains('username') || message.toLowerCase().contains('business')) {
          return 'This username or business name is already taken.';
        }
        return 'Some of this information is already registered. Please check and try again.';
      }
      if (message.contains('Token has expired or is invalid')) {
        return 'The verification code has expired or is invalid. Please request a new one.';
      }
      return 'Error: $message';
    }
    return 'Error: ${e.toString()}';
  }

  Future<void> signOut() async {
    await SupabaseConfig.client.auth.signOut();
  }
}
