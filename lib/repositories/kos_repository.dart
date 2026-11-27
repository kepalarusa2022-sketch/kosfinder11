import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Exception khusus operasi data kos dengan pesan yang ramah pengguna.
class KosRepositoryException implements Exception {
  const KosRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak baca daftar kos publik.
abstract class KosRepository {
  /// Mengambil seluruh daftar kos publik untuk halaman pencarian pencari.
  Future<List<Kos>> fetchPublicKos();
}

/// Kontrak lengkap baca & kelola data kos milik pemilik.
abstract class KosManageRepository implements KosRepository {
  /// Mengambil daftar kos milik [ownerId].
  Future<List<Kos>> fetchOwnerKos(String ownerId);

  /// Menambahkan kos baru milik pemilik yang sedang login.
  Future<Kos> createKos(Kos kos);

  /// Memperbarui data kos milik pemilik yang sedang login.
  Future<Kos> updateKos(Kos kos);

  /// Menghapus kos milik pemilik yang sedang login.
  Future<void> deleteKos(String id);
}

/// Implementasi [KosManageRepository] menggunakan Supabase PostgREST dan RLS.
class SupabaseKosRepository implements KosManageRepository {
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
      throw KosRepositoryException(mapPostgrestKosError(error));
    } catch (error) {
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }

  @override
  Future<List<Kos>> fetchOwnerKos(String ownerId) async {
    try {
      final rows = await _client
          .from('kos')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      return rows
          .map<Kos>((row) => Kos.fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } on PostgrestException catch (error) {
      throw KosRepositoryException(mapPostgrestKosError(error));
    } catch (error) {
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }

  @override
  Future<Kos> createKos(Kos kos) async {
    try {
      final inserted = await _client
          .from('kos')
          .insert(kos.toPayload())
          .select()
          .single();

      return Kos.fromMap(Map<String, dynamic>.from(inserted));
    } on PostgrestException catch (error) {
      throw KosRepositoryException(mapPostgrestKosError(error));
    } catch (error) {
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    try {
      final updated = await _client
          .from('kos')
          .update(kos.toPayload())
          .eq('id', kos.id)
          .select()
          .maybeSingle();

      if (updated == null) {
        throw const KosRepositoryException(
          'Akses ditolak: hanya pemilik kos yang dapat mengubah data ini.',
        );
      }

      return Kos.fromMap(Map<String, dynamic>.from(updated));
    } on PostgrestException catch (error) {
      throw KosRepositoryException(mapPostgrestKosError(error));
    } catch (error) {
      if (error is KosRepositoryException) rethrow;
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }

  @override
  Future<void> deleteKos(String id) async {
    try {
      final deleted = await _client
          .from('kos')
          .delete()
          .eq('id', id)
          .select('id')
          .maybeSingle();

      if (deleted == null) {
        throw const KosRepositoryException(
          'Akses ditolak: hanya pemilik kos yang dapat menghapus data ini.',
        );
      }
    } on PostgrestException catch (error) {
      throw KosRepositoryException(mapPostgrestKosError(error));
    } catch (error) {
      if (error is KosRepositoryException) rethrow;
      throw KosRepositoryException(mapKosNetworkError(error));
    }
  }
}

/// Mengubah error PostgREST (termasuk penolakan RLS) menjadi pesan ramah pengguna.
String mapPostgrestKosError(PostgrestException error) {
  final msgLower = error.message.toLowerCase();
  if (error.code == '42501' || msgLower.contains('row-level security')) {
    return 'Akses ditolak oleh aturan keamanan (RLS): hanya pemilik sah yang dapat mengubah data ini.';
  }
  return 'Gagal memproses data kos di server: ${error.message}';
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
