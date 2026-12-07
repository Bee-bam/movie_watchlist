import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_local_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider<AuthLocalRepository>((ref) {
  return AuthLocalRepository();
});

class AuthNotifier extends Notifier<AuthState> {
  AuthLocalRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    Future.microtask(_restoreSession);
    return const AuthState(isLoading: true);
  }

  Future<void> _restoreSession() async {
    try {
      final user = await _repository.getCurrentUser();
      state = AuthState(user: user);
    } catch (e) {
      state = AuthState(errorMessage: e.toString());
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final user = await _repository.login(email, password);

      state = AuthState(user: user);
    } catch (e) {
      state = AuthState(errorMessage: e.toString());
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _repository.register(
        username: username,
        email: email,
        password: password,
      );

      state = const AuthState();

      return true;
    } catch (e) {
      state = AuthState(errorMessage: e.toString());

      return false;
    }
  }

  Future<void> logout() async {
    await _repository.clearSession();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
