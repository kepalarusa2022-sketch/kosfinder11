import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _StubKosRepo implements KosRepository {
  @override
  Future<List<Kos>> fetchPublicKos() async => const [
        Kos(
          id: '1',
          ownerId: 'owner-1',
          nama: 'Kos Publik',
          area: 'Singaraja',
          alamat: 'Jl. Ahmad Yani',
          hargaPerBulan: 800000,
          jenisKos: 'Campur',
          fasilitas: ['WiFi'],
          kamarTersedia: 2,
          kontak: '081234567890',
          deskripsi: 'Kos publik.',
        ),
      ];
}

class _FakeAuthRepo implements AuthRepository {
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
    if (nextError != null) throw nextError!;
    _user = OwnerUser(id: 'u1', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    if (nextError != null) throw nextError!;
    _user = OwnerUser(id: 'u2', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('US03-AC1 & AC2: register/login pemilik lalu logout, daftar tetap tampil', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepo();

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: _StubKosRepo(),
        authRepository: authRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Tanpa login, daftar kos publik tetap tampil
    expect(find.text('Kos Publik'), findsOneWidget);

    // Buka halaman login lalu pindah ke mode daftar
    await tester.tap(find.byKey(const Key('owner_auth_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auth_toggle_mode_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'pemilikA@kos.test',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'rahasia123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Pemilik: pemilikA@kos.test'), findsOneWidget);

    // Logout
    await tester.tap(find.byKey(const Key('owner_logout_button')));
    await tester.pumpAndSettle();

    expect(find.text('Pemilik: pemilikA@kos.test'), findsNothing);
    expect(find.text('Kos Publik'), findsOneWidget);
  });

  testWidgets('US03-AC3: password salah menampilkan pesan error tanpa crash', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepo()
      ..nextError = const AuthRepositoryException('Email atau password salah.');

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: _StubKosRepo(),
        authRepository: authRepo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('owner_auth_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'pemilikA@kos.test',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'salah123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });
}
