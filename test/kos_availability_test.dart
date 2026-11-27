import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _RoomFakeKosRepo implements KosManageRepository {
  Kos _kos = const Kos(
    id: 'k1',
    ownerId: 'owner-a',
    nama: 'Kos Melati',
    area: 'Singaraja',
    alamat: 'Jl. Udayana',
    hargaPerBulan: 900000,
    jenisKos: 'Putri',
    fasilitas: ['WiFi'],
    kamarTersedia: 1,
    kontak: '081234567890',
    deskripsi: 'Bersih dan aman.',
  );

  @override
  Future<List<Kos>> fetchPublicKos() async => [_kos];

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async =>
      _kos.ownerId == ownerId ? [_kos] : const [];

  @override
  Future<Kos> createKos(Kos kos) async {
    _kos = kos.copyWith(id: 'k1');
    return _kos;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    _kos = kos;
    return _kos;
  }

  @override
  Future<void> deleteKos(String id) async {}
}

class _RoomFakeAuthRepo implements AuthRepository {
  final _controller = StreamController<OwnerUser?>.broadcast();
  final OwnerUser _user = const OwnerUser(id: 'owner-a', email: 'a@kos.test');

  @override
  OwnerUser? get currentUser => _user;

  @override
  Stream<OwnerUser?> get authStateChanges => _controller.stream;

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async =>
      _user;

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async =>
      _user;

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('US05-AC1 & AC2: pemilik ubah kamar ke 0 -> daftar & detail tampil Penuh', (
    WidgetTester tester,
  ) async {
    final kosRepo = _RoomFakeKosRepo();
    final authRepo = _RoomFakeAuthRepo();

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: kosRepo,
        authRepository: authRepo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 kamar tersedia'), findsOneWidget);

    // Masuk ke Kelola Kos dan turunkan kamar dari 1 -> 0
    await tester.tap(find.byKey(const Key('manage_owner_kos_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('decrease_room_k1')));
    await tester.pumpAndSettle();

    expect(find.text('Penuh'), findsOneWidget);

    // Kembali ke daftar pencari dan buka detail
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Penuh'), findsOneWidget);

    await tester.tap(find.text('Kos Melati'));
    await tester.pumpAndSettle();

    expect(find.text('Penuh'), findsOneWidget);
  });
}
