import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _CrudFakeKosRepo implements KosManageRepository {
  final List<Kos> _items = [
    const Kos(
      id: 'kos-a1',
      ownerId: 'owner-a',
      nama: 'Kos Milik A',
      area: 'Singaraja',
      alamat: 'Jl. Udayana',
      hargaPerBulan: 900000,
      jenisKos: 'Putri',
      fasilitas: ['WiFi'],
      kamarTersedia: 2,
      kontak: '081234567890',
      deskripsi: 'Awal',
    ),
  ];

  String currentOwnerId = 'owner-a';

  @override
  Future<List<Kos>> fetchPublicKos() async => List.unmodifiable(_items);

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async =>
      _items.where((k) => k.ownerId == ownerId).toList();

  @override
  Future<Kos> createKos(Kos kos) async {
    final created = kos.copyWith(id: 'kos-${_items.length + 1}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    final idx = _items.indexWhere((k) => k.id == kos.id);
    if (idx == -1 || _items[idx].ownerId != currentOwnerId) {
      throw const KosRepositoryException(
        'Akses ditolak: hanya pemilik kos yang dapat mengubah data ini.',
      );
    }
    _items[idx] = kos;
    return kos;
  }

  @override
  Future<void> deleteKos(String id) async {
    final idx = _items.indexWhere((k) => k.id == id);
    if (idx == -1 || _items[idx].ownerId != currentOwnerId) {
      throw const KosRepositoryException(
        'Akses ditolak: hanya pemilik kos yang dapat menghapus data ini.',
      );
    }
    _items.removeAt(idx);
  }
}

class _CrudFakeAuthRepo implements AuthRepository {
  _CrudFakeAuthRepo(this._user);

  final _controller = StreamController<OwnerUser?>.broadcast();
  OwnerUser? _user;

  @override
  OwnerUser? get currentUser => _user;

  @override
  Stream<OwnerUser?> get authStateChanges => _controller.stream;

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    _user = OwnerUser(id: 'owner-b', email: email);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async =>
      signIn(email: email, password: password);

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

void main() {
  testWidgets('US04-AC1, AC2, AC3: validasi harga >= 500rb, tambah, dan hapus dengan konfirmasi', (
    WidgetTester tester,
  ) async {
    final kosRepo = _CrudFakeKosRepo();
    final authRepo = _CrudFakeAuthRepo(
      const OwnerUser(id: 'owner-a', email: 'a@kos.test'),
    );

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: kosRepo,
        authRepository: authRepo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('manage_owner_kos_button')));
    await tester.pumpAndSettle();
    expect(find.text('Kos Milik A'), findsOneWidget);

    // Tambah kos dengan harga di bawah Rp500.000 harus ditolak form
    await tester.tap(find.byKey(const Key('add_kos_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('kos_nama_field')), 'Kos Baru');
    await tester.enterText(find.byKey(const Key('kos_area_field')), 'Singaraja');
    await tester.enterText(find.byKey(const Key('kos_harga_field')), '400000');
    await tester.enterText(
      find.byKey(const Key('kos_kontak_field')),
      '081234567899',
    );
    await tester.ensureVisible(find.byKey(const Key('kos_submit_button')));
    await tester.tap(find.byKey(const Key('kos_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Harga minimal Rp500.000/bulan.'), findsOneWidget);

    // Perbaiki nominal harga >= 500000 dan simpan
    await tester.enterText(find.byKey(const Key('kos_harga_field')), '750000');
    await tester.ensureVisible(find.byKey(const Key('kos_submit_button')));
    await tester.tap(find.byKey(const Key('kos_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Kos Baru'), findsOneWidget);

    // Hapus dengan konfirmasi
    await tester.tap(find.byKey(const Key('delete_kos_kos-a1')));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Kos?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm_delete_kos-a1')));
    await tester.pumpAndSettle();

    expect(find.text('Kos Milik A'), findsNothing);
  });

  testWidgets('US04-AC4: pemilik B tidak melihat tombol kelola untuk kos milik A', (
    WidgetTester tester,
  ) async {
    final kosRepo = _CrudFakeKosRepo()..currentOwnerId = 'owner-b';
    final authRepo = _CrudFakeAuthRepo(
      const OwnerUser(id: 'owner-b', email: 'b@kos.test'),
    );

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: kosRepo,
        authRepository: authRepo,
      ),
    );
    await tester.pumpAndSettle();

    // Kos milik A tampil di daftar publik
    expect(find.text('Kos Milik A'), findsOneWidget);

    // Masuk ke halaman Kelola Kos Saya sebagai pemilik B
    await tester.tap(find.byKey(const Key('manage_owner_kos_button')));
    await tester.pumpAndSettle();

    expect(find.text('Kos Milik A'), findsNothing);
    expect(
      find.textContaining('Anda belum memiliki data kos.'),
      findsOneWidget,
    );
  });
}
