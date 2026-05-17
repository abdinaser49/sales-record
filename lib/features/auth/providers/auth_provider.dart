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
      if (response.user != null) {
        state = state.copyWith(
          user: response.user,
          isAdmin: response.user?.email == adminEmail,
        );
      }
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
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
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await SupabaseConfig.client.auth.resetPasswordForEmail(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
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
      state = state.copyWith(isLoading: false, error: e.toString());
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
      state = state.copyWith(isLoading: false, error: e.toString());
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
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  Future<void> signOut() async {
    await SupabaseConfig.client.auth.signOut();
  }
}
