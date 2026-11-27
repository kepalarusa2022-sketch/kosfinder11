import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formatRupiah memformat ribuan dengan pemisah titik', () {
      expect(formatRupiah(500000), 'Rp500.000');
      expect(formatRupiah(900000), 'Rp900.000');
      expect(formatRupiah(1500000), 'Rp1.500.000');
      expect(formatRupiah(2500000), 'Rp2.500.000');
    });

    test('formatRupiahPerBulan menambahkan akhiran /bln', () {
      expect(formatRupiahPerBulan(500000), 'Rp500.000/bln');
      expect(formatRupiahPerBulan(2000000), 'Rp2.000.000/bln');
    });
  });

  group('Kos model', () {
    test('fromMap memetakan data Supabase dan toPayload mempertahankan nilai', () {
      final raw = <String, dynamic>{
        'id': 'kos-1',
        'owner_id': 'owner-1',
        'nama': 'Kos Melati',
        'area': 'Singaraja',
        'alamat': 'Jl. Udayana No. 10',
        'harga_per_bulan': 900000,
        'jenis_kos': 'Putri',
        'fasilitas': ['WiFi', 'Parkir Motor'],
        'kamar_tersedia': 2,
        'kontak': '081234567890',
        'deskripsi': 'Dekat kampus Undiksha.',
        'created_at': '2026-11-28T03:00:00Z',
      };

      final kos = Kos.fromMap(raw);

      expect(kos.id, 'kos-1');
      expect(kos.ownerId, 'owner-1');
      expect(kos.nama, 'Kos Melati');
      expect(kos.area, 'Singaraja');
      expect(kos.hargaPerBulan, 900000);
      expect(kos.fasilitas, ['WiFi', 'Parkir Motor']);
      expect(kos.kamarTersedia, 2);
      expect(kos.isFull, isFalse);
      expect(kos.createdAt, isNotNull);

      final payload = kos.toPayload();
      expect(payload['owner_id'], 'owner-1');
      expect(payload['harga_per_bulan'], 900000);
      expect(payload.containsKey('id'), isFalse);
    });

    test('isFull bernilai true saat kamarTersedia nol', () {
      final kos = Kos.fromMap({
        'id': 'kos-2',
        'owner_id': 'owner-1',
        'nama': 'Kos Penuh',
        'area': 'Banyuasri',
        'harga_per_bulan': 500000,
        'jenis_kos': 'Campur',
        'kamar_tersedia': 0,
        'kontak': '081234567891',
      });

      expect(kos.isFull, isTrue);
    });
  });

  group('mapKosNetworkError', () {
    test('mengubah error koneksi menjadi pesan offline yang ramah', () {
      final message = mapKosNetworkError(
        Exception('SocketException: Failed host lookup'),
      );

      expect(message, contains('koneksi internet'));
    });
  });
}
