# KosFinder

Aplikasi mobile Android (Flutter) untuk mencari informasi kos di sekitar kampus dan mengelola data kos milik pemilik dengan backend Supabase.

## Cara Menjalankan

Konfigurasi Supabase **tidak** disimpan di dalam kode maupun file `.env` yang masuk Git. Berikan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` melalui `--dart-define` saat menjalankan atau mem-build aplikasi (ganti nilai contoh di bawah dengan kredensial proyek Supabase Anda):

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-anda
```

Untuk PowerShell (satu baris):

```powershell
flutter run --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-anda
```

Untuk build APK:

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-anda
```
