import 'package:supabase_flutter/supabase_flutter.dart';

/// Ringkasan akun pemilik kos yang sedang aktif.
class OwnerUser {
  const OwnerUser({
    required this.id,
    required this.email,
  });

  final String id;
  final String email;
}

/// Exception autentikasi dengan pesan berbahasa Indonesia.
class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Kontrak autentikasi pemilik kos agar dapat diuji tanpa jaringan nyata.
abstract class AuthRepository {
  OwnerUser? get currentUser;
  Stream<OwnerUser?> get authStateChanges;

  Future<OwnerUser> signIn({
    required String email,
    required String password,
  });

  Future<OwnerUser> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Implementasi [AuthRepository] menggunakan Supabase Auth.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  OwnerUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<OwnerUser?> get authStateChanges =>
      _client.auth.onAuthStateChange.map((state) => _mapUser(state.session?.user));

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthRepositoryException('Gagal masuk. Silakan coba lagi.');
      }
      return user;
    } on AuthException catch (error) {
      throw AuthRepositoryException(mapAuthErrorMessage(error.message));
    } catch (error) {
      if (error is AuthRepositoryException) rethrow;
      throw AuthRepositoryException(mapAuthNetworkError(error));
    }
  }

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthRepositoryException('Gagal mendaftar. Silakan coba lagi.');
      }
      if (response.session == null) {
        throw const AuthRepositoryException(
          'Akun dibuat, namun konfirmasi email masih aktif di Supabase. '
          'Cek email atau matikan Confirm Email di pengaturan Supabase Auth.',
        );
      }
      return user;
    } on AuthException catch (error) {
      throw AuthRepositoryException(mapAuthErrorMessage(error.message));
    } catch (error) {
      if (error is AuthRepositoryException) rethrow;
      throw AuthRepositoryException(mapAuthNetworkError(error));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthRepositoryException(mapAuthErrorMessage(error.message));
    } catch (error) {
      throw AuthRepositoryException(mapAuthNetworkError(error));
    }
  }

  OwnerUser? _mapUser(User? user) {
    if (user == null) return null;
    return OwnerUser(id: user.id, email: user.email ?? '');
  }
}

/// Menerjemahkan pesan error umum Supabase Auth ke bahasa Indonesia.
String mapAuthErrorMessage(String rawMessage) {
  final lower = rawMessage.toLowerCase();
  if (lower.contains('invalid login credentials')) {
    return 'Email atau password salah.';
  }
  if (lower.contains('already registered')) {
    return 'Email sudah terdaftar. Silakan masuk.';
  }
  if (lower.contains('email not confirmed')) {
    return 'Email belum dikonfirmasi. Cek kotak masuk Anda.';
  }
  if (lower.contains('password should be at least')) {
    return 'Password minimal 6 karakter.';
  }
  if (lower.contains('unable to validate email')) {
    return 'Format email tidak valid.';
  }
  return 'Autentikasi gagal: $rawMessage';
}

/// Menerjemahkan error jaringan autentikasi menjadi pesan yang ramah pengguna.
String mapAuthNetworkError(Object error) {
  final text = error.toString().toLowerCase();
  if (text.contains('socketexception') ||
      text.contains('failed host lookup') ||
      text.contains('clientexception') ||
      text.contains('connection') ||
      text.contains('timed out')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
  }
  return 'Terjadi kesalahan autentikasi. Silakan coba lagi.';
}
