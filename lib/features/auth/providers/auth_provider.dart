import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_service.dart';
import '../models/cadet_profile.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// Auth state
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final CadetProfile? profile;
  final String? error;

  const AuthState({
    required this.status,
    this.profile,
    this.error,
  });

  const AuthState.initial() : this(status: AuthStatus.initial);

  AuthState copyWith({
    AuthStatus? status,
    CadetProfile? profile,
    String? error,
  }) =>
      AuthState(
        status: status ?? this.status,
        profile: profile ?? this.profile,
        error: error,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AuthState.initial());

  Future<void> checkSession() async {
    state = state.copyWith(status: AuthStatus.loading);
    final loggedIn = await _authService.isLoggedIn();
    if (loggedIn) {
      final resp = await _authService.getProfile();
      if (resp.hasData) {
        state = AuthState(status: AuthStatus.authenticated, profile: resp.data);
      } else {
        state = AuthState(status: AuthStatus.unauthenticated);
      }
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({required String username, required String password}) async {
    state = state.copyWith(status: AuthStatus.loading);
    final resp = await _authService.login(username: username, password: password);
    if (resp.hasData) {
      state = AuthState(status: AuthStatus.authenticated, profile: resp.data);
      return true;
    } else {
      state = AuthState(status: AuthStatus.error, error: resp.error);
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
