import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FakeKosRepository implements KosRepository {
  _FakeKosRepository({
    this.items = const [],
    this.error,
  });

  List<Kos> items;
  Exception? error;

  @override
  Future<List<Kos>> fetchPublicKos() async {
    if (error != null) {
      throw error!;
    }
    return items;
  }
}

Kos _sampleKos() => const Kos(
      id: '1',
      ownerId: 'owner-1',
      nama: 'Kos Melati',
      area: 'Singaraja',
      alamat: 'Jl. Udayana No. 5',
      hargaPerBulan: 900000,
      jenisKos: 'Putri',
      fasilitas: ['WiFi', 'Parkir Motor'],
      kamarTersedia: 3,
      kontak: '081234567890',
      deskripsi: 'Lingkungan tenang dekat kampus.',
    );

void main() {
  testWidgets('US01-AC1: daftar kos tampil dan detail kos dapat dibuka', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(items: [_sampleKos()]);

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Singaraja'), findsOneWidget);
    expect(find.text('Rp900.000/bln'), findsOneWidget);

    await tester.tap(find.text('Kos Melati'));
    await tester.pumpAndSettle();

    expect(find.text('081234567890'), findsOneWidget);
    expect(find.text('Lingkungan tenang dekat kampus.'), findsOneWidget);
    expect(find.text('WiFi'), findsOneWidget);
  });

  testWidgets('US01-AC2: menampilkan pesan saat data kos kosong', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(items: const []);

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data kos tersedia.'), findsOneWidget);
  });

  testWidgets('US01-AC3: menampilkan pesan error & coba lagi saat offline', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(
      error: const KosRepositoryException('Tidak dapat terhubung ke server.'),
    );

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat terhubung ke server.'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    repo.error = null;
    repo.items = [_sampleKos()];

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('US01-AC3: muat ulang saat offline setelah data tampil memunculkan banner error', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(items: [_sampleKos()]);

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kos Melati'), findsOneWidget);

    repo.error = const KosRepositoryException('Tidak dapat terhubung ke server.');
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat terhubung ke server.'), findsOneWidget);
    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('US06-AC1: halaman About menampilkan NIM dan Nama pembuat', (
    WidgetTester tester,
  ) async {
    final repo = _FakeKosRepository(items: const []);

    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: repo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('2415051101 - Jack Rich Loro'), findsOneWidget);
  });
}
