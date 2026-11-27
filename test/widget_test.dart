import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/config/supabase_config.dart';
import 'package:kosfinder/main.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _StubKosRepository implements KosRepository {
  @override
  Future<List<Kos>> fetchPublicKos() async => const [];
}

void main() {
  test('SupabaseConfig default is not configured without dart-define', () {
    expect(SupabaseConfig.url, isEmpty);
    expect(SupabaseConfig.anonKey, isEmpty);
    expect(SupabaseConfig.isConfigured, isFalse);
  });

  testWidgets('Menampilkan pesan konfigurasi saat Supabase belum disetel', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp(isSupabaseConfigured: false));

    expect(find.text('KosFinder'), findsOneWidget);
    expect(
      find.textContaining('Konfigurasi Supabase belum diisi'),
      findsOneWidget,
    );
  });

  testWidgets('Menampilkan daftar kos saat Supabase sudah dikonfigurasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      KosFinderApp(
        isSupabaseConfigured: true,
        kosRepository: _StubKosRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.text('Belum ada data kos tersedia.'), findsOneWidget);
  });
}
