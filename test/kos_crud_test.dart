import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _InMemoryKosManageRepository implements KosManageRepository {
  final List<Kos> _store = [
    const Kos(
      id: 'kos-a',
      ownerId: 'owner-a',
      nama: 'Kos Pemilik A',
      area: 'Singaraja',
      alamat: 'Jl. Udayana',
      hargaPerBulan: 900000,
      jenisKos: 'Putri',
      fasilitas: ['WiFi'],
      kamarTersedia: 2,
      kontak: '081234567890',
      deskripsi: 'Milik A',
    ),
  ];

  String currentUserId = 'owner-a';

  @override
  Future<List<Kos>> fetchPublicKos() async => List.unmodifiable(_store);

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async =>
      _store.where((item) => item.ownerId == ownerId).toList();

  @override
  Future<Kos> createKos(Kos kos) async {
    if (kos.ownerId != currentUserId) {
      throw const KosRepositoryException(
        'Akses ditolak oleh aturan keamanan (RLS): hanya pemilik sah yang dapat mengubah data ini.',
      );
    }
    final created = kos.copyWith(id: 'kos-${_store.length + 1}');
    _store.insert(0, created);
    return created;
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    final index = _store.indexWhere((item) => item.id == kos.id);
    if (index == -1 || _store[index].ownerId != currentUserId) {
      throw const KosRepositoryException(
        'Akses ditolak: hanya pemilik kos yang dapat mengubah data ini.',
      );
    }
    _store[index] = kos;
    return kos;
  }

  @override
  Future<void> deleteKos(String id) async {
    final index = _store.indexWhere((item) => item.id == id);
    if (index == -1 || _store[index].ownerId != currentUserId) {
      throw const KosRepositoryException(
        'Akses ditolak: hanya pemilik kos yang dapat menghapus data ini.',
      );
    }
    _store.removeAt(index);
  }
}

void main() {
  test('US04-AC1 & AC3: pemilik A tambah, ubah, dan hapus kos miliknya', () async {
    final repo = _InMemoryKosManageRepository();
    final provider = KosProvider(repo);
    await provider.loadKos();
    await provider.loadOwnerKos('owner-a');

    expect(provider.ownerKos.length, 1);

    final created = await provider.createKos(
      const Kos(
        id: '',
        ownerId: 'owner-a',
        nama: 'Kos Baru A',
        area: 'Banyuasri',
        alamat: 'Jl. Diponegoro',
        hargaPerBulan: 750000,
        jenisKos: 'Putra',
        fasilitas: ['WiFi'],
        kamarTersedia: 3,
        kontak: '08111222333',
        deskripsi: 'Baru',
      ),
    );
    expect(created, isTrue);
    expect(provider.ownerKos.length, 2);
    expect(provider.items.any((k) => k.nama == 'Kos Baru A'), isTrue);

    final target = provider.ownerKos.first;
    final updated = await provider.updateKos(
      target.copyWith(hargaPerBulan: 850000),
    );
    expect(updated, isTrue);
    expect(
      provider.items.firstWhere((k) => k.id == target.id).hargaPerBulan,
      850000,
    );

    final deleted = await provider.deleteKos(target.id);
    expect(deleted, isTrue);
    expect(provider.ownerKos.length, 1);
  });

  test('US04-AC4: pemilik B ditolak saat mencoba mengubah atau menghapus kos milik A', () async {
    final repo = _InMemoryKosManageRepository();
    final provider = KosProvider(repo);
    await provider.loadKos();

    // Login beralih ke pemilik B
    repo.currentUserId = 'owner-b';
    final kosMilikA = provider.items.first;

    final updated = await provider.updateKos(
      kosMilikA.copyWith(nama: 'Dibajak B'),
    );
    expect(updated, isFalse);
    expect(provider.actionError, contains('Akses ditolak'));
    expect(provider.items.first.nama, 'Kos Pemilik A');

    final deleted = await provider.deleteKos(kosMilikA.id);
    expect(deleted, isFalse);
    expect(provider.actionError, contains('Akses ditolak'));
    expect(provider.items.length, 1);

    // Pastikan mapping kode RLS PostgREST 42501 menghasilkan pesan penolakan yang jelas
    final rlsMsg = mapPostgrestKosError(
      const PostgrestException(
        message: 'new row violates row-level security policy',
        code: '42501',
      ),
    );
    expect(rlsMsg, contains('Akses ditolak'));
  });
}
