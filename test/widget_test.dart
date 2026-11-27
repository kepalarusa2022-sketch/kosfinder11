import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/config/supabase_config.dart';
import 'package:kosfinder/main.dart';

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

  testWidgets('Menampilkan halaman siap saat Supabase sudah dikonfigurasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp(isSupabaseConfigured: true));

    expect(find.text('KosFinder'), findsOneWidget);
    expect(
      find.textContaining('KosFinder terhubung ke Supabase'),
      findsOneWidget,
    );
  });
}
