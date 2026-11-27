import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/kos_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kos_repository.dart';
import 'screens/kos_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isConfigured = SupabaseConfig.isConfigured;
  if (isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
  }

  runApp(KosFinderApp(isSupabaseConfigured: isConfigured));
}

/// Root widget aplikasi KosFinder.
class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    required this.isSupabaseConfigured,
    this.kosRepository,
    this.authRepository,
  });

  final bool isSupabaseConfigured;
  final KosRepository? kosRepository;
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    if (!isSupabaseConfigured) {
      return MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const _MissingConfigPage(),
      );
    }

    final resolvedKosRepo =
        kosRepository ?? SupabaseKosRepository(Supabase.instance.client);
    final resolvedAuthRepo = authRepository ??
        (kosRepository != null
            ? _StubGuestAuthRepository()
            : SupabaseAuthRepository(Supabase.instance.client));

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KosProvider(resolvedKosRepo)),
        ChangeNotifierProvider(create: (_) => AuthProvider(resolvedAuthRepo)),
      ],
      child: MaterialApp(
        title: 'KosFinder',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const KosListScreen(),
      ),
    );
  }
}

class _MissingConfigPage extends StatelessWidget {
  const _MissingConfigPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KosFinder')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Konfigurasi Supabase belum diisi.\n'
            'Jalankan aplikasi dengan --dart-define=SUPABASE_URL=... '
            'dan --dart-define=SUPABASE_ANON_KEY=...',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// Fallback auth repository untuk widget test daftar publik tanpa mock auth eksplisit.
class _StubGuestAuthRepository implements AuthRepository {
  @override
  OwnerUser? get currentUser => null;

  @override
  Stream<OwnerUser?> get authStateChanges => const Stream<OwnerUser?>.empty();

  @override
  Future<OwnerUser> signIn({
    required String email,
    required String password,
  }) =>
      Future.error(
        const AuthRepositoryException('Auth tidak dikonfigurasi pada stub.'),
      );

  @override
  Future<OwnerUser> signUp({
    required String email,
    required String password,
  }) =>
      Future.error(
        const AuthRepositoryException('Auth tidak dikonfigurasi pada stub.'),
      );

  @override
  Future<void> signOut() async {}
}
