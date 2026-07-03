import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/supabase_config.dart';

// ─── Subscription State ───
class SubscriptionState {
  final bool isLoading;
  final bool hasActiveSubscription;
  final Map<String, dynamic>? activeSubscription;
  final List<Map<String, dynamic>> allSubscriptions;
  final String? error;

  SubscriptionState({
    this.isLoading = true,
    this.hasActiveSubscription = false,
    this.activeSubscription,
    this.allSubscriptions = const [],
    this.error,
  });

  SubscriptionState copyWith({
    bool? isLoading,
    bool? hasActiveSubscription,
    Map<String, dynamic>? activeSubscription,
    bool clearActiveSubscription = false,
    List<Map<String, dynamic>>? allSubscriptions,
    String? error,
  }) {
    return SubscriptionState(
      isLoading: isLoading ?? this.isLoading,
      hasActiveSubscription: hasActiveSubscription ?? this.hasActiveSubscription,
      activeSubscription: clearActiveSubscription
          ? null
          : (activeSubscription ?? this.activeSubscription),
      allSubscriptions: allSubscriptions ?? this.allSubscriptions,
      error: error,
    );
  }
}

// ─── Ban State ───
class BanState {
  final bool isLoading;
  final bool isBanned;
  final String? reason;
  final String? banDate;
  final String? error;

  BanState({
    this.isLoading = true,
    this.isBanned = false,
    this.reason,
    this.banDate,
    this.error,
  });

  BanState copyWith({
    bool? isLoading,
    bool? isBanned,
    String? reason,
    String? banDate,
    String? error,
  }) {
    return BanState(
      isLoading: isLoading ?? this.isLoading,
      isBanned: isBanned ?? this.isBanned,
      reason: reason ?? this.reason,
      banDate: banDate ?? this.banDate,
      error: error,
    );
  }
}

// ─── Ban Check Provider ───
final banCheckProvider = StateNotifierProvider<BanCheckNotifier, BanState>((ref) {
  return BanCheckNotifier();
});

class BanCheckNotifier extends StateNotifier<BanState> {
  BanCheckNotifier() : super(BanState());

  Future<bool> checkIfBanned() async {
    state = state.copyWith(isLoading: true);
    try {
      final userResponse = await SupabaseConfig.client.auth.getUser();
      final user = userResponse.user;

      if (user == null) {
        state = state.copyWith(isLoading: false, isBanned: true);
        return true;
      }

      final userData = await SupabaseConfig.client
          .from('users')
          .select('status, ban_reason, banned_at')
          .eq('id', user.id)
          .maybeSingle();

      if (userData == null || userData['status'] == 'blocked') {
        state = state.copyWith(
          isLoading: false,
          isBanned: true,
          reason: userData?['ban_reason'] ?? "Violation of terms and conditions",
          banDate: userData?['banned_at'],
        );
        return true;
      }

      state = state.copyWith(isLoading: false, isBanned: false);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, isBanned: true, error: e.toString());
      return true;
    }
  }
}

// ─── Subscription Provider ───
final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((ref) {
  return SubscriptionNotifier();
});

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  RealtimeChannel? _subscriptionChannel;

  SubscriptionNotifier() : super(SubscriptionState());

  /// Check if the current user has an active subscription
  Future<bool> checkSubscription() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          hasActiveSubscription: false,
          clearActiveSubscription: true,
        );
        return false;
      }

      final now = DateTime.now().toUtc().toIso8601String();
      final data = await SupabaseConfig.client
          .from('subscriptions')
          .select()
          .eq('user_id', user.id)
          .eq('status', 'active')
          .gt('end_date', now)
          .order('end_date', ascending: false)
          .limit(1);

      if (data.isNotEmpty) {
        state = state.copyWith(
          isLoading: false,
          hasActiveSubscription: true,
          activeSubscription: data.first,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          hasActiveSubscription: false,
          clearActiveSubscription: true,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasActiveSubscription: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Fetch all subscriptions for profile display
  Future<void> fetchAllSubscriptions() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) return;

      final data = await SupabaseConfig.client
          .from('subscriptions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      state = state.copyWith(allSubscriptions: List<Map<String, dynamic>>.from(data));
    } catch (e) {
      // Silently fail, not critical
    }
  }

  /// Setup real-time listener for subscription changes
  void setupRealtimeListener({
    required Function() onSubscriptionExpired,
    required Function() onSubscriptionActivated,
  }) {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    _subscriptionChannel?.unsubscribe();

    _subscriptionChannel = SupabaseConfig.client
        .channel('subscription_changes_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'subscriptions',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            // Re-check subscription status
            checkSubscription().then((isActive) {
              if (!isActive) {
                onSubscriptionExpired();
              } else {
                onSubscriptionActivated();
              }
            });
          },
        )
        .subscribe();
  }

  /// Dispose the real-time listener
  void disposeListener() {
    _subscriptionChannel?.unsubscribe();
    _subscriptionChannel = null;
  }

  @override
  void dispose() {
    disposeListener();
    super.dispose();
  }
}

// ─── User Status Real-Time Listener Provider ───
final userStatusProvider =
    StateNotifierProvider<UserStatusNotifier, bool>((ref) {
  return UserStatusNotifier();
});

class UserStatusNotifier extends StateNotifier<bool> {
  RealtimeChannel? _userChannel;

  // state = true means user is active, false means blocked
  UserStatusNotifier() : super(true);

  void setupRealtimeListener({
    required Function() onUserBlocked,
  }) {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    _userChannel?.unsubscribe();

    _userChannel = SupabaseConfig.client
        .channel('user_status_${user.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: user.id,
          ),
          callback: (payload) {
            final newStatus = payload.newRecord['status'];
            if (newStatus == 'blocked') {
              state = false;
              onUserBlocked();
            }
          },
        )
        .subscribe();
  }

  void disposeListener() {
    _userChannel?.unsubscribe();
    _userChannel = null;
  }

  @override
  void dispose() {
    disposeListener();
    super.dispose();
  }
}
