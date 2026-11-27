import 'dart:async';

import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

/// Mengelola state autentikasi pemilik kos (register, login, logout).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository) {
    _currentUser = _repository.currentUser;
    _subscription = _repository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  StreamSubscription<OwnerUser?>? _subscription;

  OwnerUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  OwnerUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Masuk sebagai pemilik kos dengan email dan password.
  Future<bool> signIn({
    required String email,
    required String password,
  }) =>
      _authenticate(() => _repository.signIn(email: email, password: password));

  /// Mendaftar akun pemilik kos baru.
  Future<bool> signUp({
    required String email,
    required String password,
  }) =>
      _authenticate(() => _repository.signUp(email: email, password: password));

  /// Mengakhiri sesi pemilik kos.
  Future<void> signOut() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
      _currentUser = null;
    } on AuthRepositoryException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Gagal keluar akun. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _authenticate(Future<OwnerUser> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await action();
      return true;
    } on AuthRepositoryException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
