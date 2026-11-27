import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeFilterKosRepository implements KosRepository {
  _FakeFilterKosRepository(this.items);

  final List<Kos> items;

  @override
  Future<List<Kos>> fetchPublicKos() async => items;
}

List<Kos> _sampleDataset() => const [
      Kos(
        id: '1',
        ownerId: 'owner-1',
        nama: 'Kos Melati',
        area: 'Singaraja',
        alamat: 'Jl. Udayana',
        hargaPerBulan: 900000,
        jenisKos: 'Putri',
        fasilitas: ['WiFi', 'Parkir Motor'],
        kamarTersedia: 2,
        kontak: '081234567890',
        deskripsi: 'Dekat kampus.',
      ),
      Kos(
        id: '2',
        ownerId: 'owner-1',
        nama: 'Kos Mewah',
        area: 'Singaraja',
        alamat: 'Jl. Ahmad Yani',
        hargaPerBulan: 2500000,
        jenisKos: 'Campur',
        fasilitas: ['WiFi', 'AC', 'Kamar Mandi Dalam'],
        kamarTersedia: 1,
        kontak: '081234567891',
        deskripsi: 'Fasilitas lengkap.',
      ),
      Kos(
        id: '3',
        ownerId: 'owner-2',
        nama: 'Kos Anggrek',
        area: 'Denpasar',
        alamat: 'Jl. Sudirman',
        hargaPerBulan: 1200000,
        jenisKos: 'Putra',
        fasilitas: ['Parkir Motor'],
        kamarTersedia: 4,
        kontak: '081234567892',
        deskripsi: 'Akses mudah.',
      ),
    ];

void main() {
  test('US02-AC1: pencarian singaraja dan Singaraja memberi hasil sama', () async {
    final provider = KosProvider(_FakeFilterKosRepository(_sampleDataset()));
    await provider.loadKos();

    provider.setSearchQuery('singaraja');
    final lowerIds = provider.items.map((k) => k.id).toList();

    provider.setSearchQuery('Singaraja');
    final titleIds = provider.items.map((k) => k.id).toList();

    expect(lowerIds, ['1', '2']);
    expect(titleIds, lowerIds);
  });

  test('US02-AC2: filter harga maksimal Rp2.000.000 & fasilitas WiFi', () async {
    final provider = KosProvider(_FakeFilterKosRepository(_sampleDataset()));
    await provider.loadKos();

    provider.setMaxHargaPerBulan(2000000);
    provider.toggleFacility('WiFi');

    expect(provider.items.map((k) => k.nama).toList(), ['Kos Melati']);
  });

  testWidgets('US02-AC3: hasil filter kosong tampilkan pesan & tombol reset', (
    WidgetTester tester,
  ) async {
    final repo = _FakeFilterKosRepository(_sampleDataset());

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();

    // Uji filter harga <= Rp2.000.000 di UI
    await tester.tap(find.byKey(const Key('toggle_filter_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('<= Rp2.000.000'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Mewah'), findsNothing);

    // Cari kata kunci yang tidak ada untuk memicu hasil kosong
    await tester.enterText(
      find.byKey(const Key('search_kos_field')),
      'Karangasem',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Tidak ada kos yang sesuai pencarian atau filter.'),
      findsOneWidget,
    );

    // Reset filter mengembalikan semua daftar
    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Mewah'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kos Anggrek'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Kos Anggrek'), findsOneWidget);
  });
}
