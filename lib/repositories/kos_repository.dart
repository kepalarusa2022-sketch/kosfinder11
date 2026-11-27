import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Exception khusus operasi data kos dengan pesan yang ramah pengguna.
class KosRepositoryException implements Exception {
  const KosRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak akses data kos agar mudah diuji dengan repository palsu.
abstract class KosRepository {
  /// Mengambil seluruh daftar kos publik untuk halaman pencarian pencari.
  Future<List<Kos>> fetchPublicKos();
}

/// Implementasi [KosRepository] menggunakan Supabase PostgREST.
class SupabaseKosRepository implements KosRepository {
  SupabaseKosRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Kos>> fetchPublicKos() async {
    try {
      final rows = await _client
          .from('kos')
          .select()
          .order('created_at', ascending: false);

      return rows
          .map<Kos>((row) => Kos.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (error) {
      throw KosRepositoryException(
        'Gagal memuat data kos dari server: ${error.message}',
      );
    } catch (error) {
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }
}

/// Mengubah error jaringan/tak terduga menjadi pesan berbahasa Indonesia yang jelas.
String mapKosNetworkError(Object error) {
  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('clientexception') ||
      text.contains('connection') ||
      text.contains('timed out')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
  }
  return 'Terjadi kesalahan saat memproses data kos. Silakan coba lagi.';
}
