import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<OwnerUser?>.broadcast();
  OwnerUser? _user;
  AuthRepositoryException? nextError;

  @override
  OwnerUser? get currentUser => _user;

  @override
  Stream<OwnerUser?> get authStateChanges => _controller.stream;

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    if (nextError != null) {
      throw nextError!;
    }
    _user = OwnerUser(id: 'uid-1', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    if (nextError != null) {
      throw nextError!;
    }
    _user = OwnerUser(id: 'uid-2', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  test('US03-AC1: register dan login valid mengaktifkan sesi pemilik', () async {
    final repo = _FakeAuthRepository();
    final provider = AuthProvider(repo);

    final registered = await provider.signUp(
      email: 'pemilik@kos.test',
      password: 'password123',
    );
    expect(registered, isTrue);
    expect(provider.isLoggedIn, isTrue);
    expect(provider.currentUser?.email, 'pemilik@kos.test');

    await provider.signOut();
    expect(provider.isLoggedIn, isFalse);

    final loggedIn = await provider.signIn(
      email: 'pemilik@kos.test',
      password: 'password123',
    );
    expect(loggedIn, isTrue);
    expect(provider.isLoggedIn, isTrue);

    provider.dispose();
    repo.dispose();
  });

  test('US03-AC2: logout mengakhiri sesi dengan bersih', () async {
    final repo = _FakeAuthRepository();
    final provider = AuthProvider(repo);

    await provider.signIn(email: 'a@kos.test', password: 'password123');
    expect(provider.isLoggedIn, isTrue);

    await provider.signOut();
    expect(provider.isLoggedIn, isFalse);
    expect(provider.currentUser, isNull);

    provider.dispose();
    repo.dispose();
  });

  test('US03-AC3: kredensial salah dan offline menampilkan error yang jelas', () async {
    final repo = _FakeAuthRepository()
      ..nextError = const AuthRepositoryException('Email atau password salah.');
    final provider = AuthProvider(repo);

    final ok = await provider.signIn(email: 'a@kos.test', password: 'salah');

    expect(ok, isFalse);
    expect(provider.isLoggedIn, isFalse);
    expect(provider.errorMessage, 'Email atau password salah.');

    expect(
      mapAuthNetworkError(Exception('SocketException: Failed host lookup')),
      contains('koneksi internet'),
    );

    provider.dispose();
    repo.dispose();
  });
}
