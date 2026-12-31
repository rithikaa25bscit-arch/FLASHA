import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/local_storage_service.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AsyncValue<UserModel?>>((ref) {
  return AuthViewModel(
    ref.watch(authRepositoryProvider),
    ref.watch(localStorageServiceProvider),
  );
});

class AuthViewModel extends StateNotifier<AsyncValue<UserModel?>> {
  AuthViewModel(this._repository, this._localStorage)
      : super(AsyncValue.data(_initialUser(_repository, _localStorage)));

  final AuthRepository _repository;
  final LocalStorageService _localStorage;

  static UserModel? _initialUser(
    AuthRepository repository,
    LocalStorageService localStorage,
  ) {
    if (repository.currentUser != null) {
      return repository.currentUser;
    }
    if (localStorage.isGuestMode()) {
      return const UserModel(uid: 'guest', displayName: 'Guest');
    }
    return null;
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _localStorage.setGuestMode(false);
      return _repository.signIn(email: email, password: password);
    });
  }

  Future<void> signUp(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _localStorage.setGuestMode(false);
      return _repository.signUp(email: email, password: password);
    });
  }

  Future<void> signInAsGuest() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _localStorage.setGuestMode(true);
      return const UserModel(uid: 'guest', displayName: 'Guest');
    });
  }

  Future<void> sendPasswordReset(String email) {
    return _repository.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _localStorage.setGuestMode(false);
      try {
        await _repository.signOut();
      } catch (_) {
        // Ignore if Firebase is not configured for offline guest sessions.
      }
      return null;
    });
  }
}
