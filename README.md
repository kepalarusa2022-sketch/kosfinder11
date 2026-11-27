# KosFinder (v0.1.0)

Aplikasi mobile Android (Flutter) dengan backend Supabase untuk membantu mahasiswa dan masyarakat mencari kos di sekitar kampus serta membantu pemilik mengelola data kos miliknya secara aman.

## Fitur Utama
- **Daftar & Detail Kos Publik (Tanpa Login)**: Melihat daftar kos beserta nominal harga per bulan (`Rp`), area, jenis kos, status ketersediaan kamar (termasuk label `Penuh` saat `0`), fasilitas, deskripsi, dan kontak pemilik.
- **Pencarian & Filter**: Pencarian area/nama kos (*case-insensitive*), filter batas nominal harga maksimal (mulai `Rp500.000/bln`), filter fasilitas, serta tombol reset saat hasil kosong.
- **Autentikasi Pemilik Kos**: Register, login, dan logout pemilik berbasis email & password melalui Supabase Auth.
- **Kelola Kos Milik Sendiri (RLS)**: Tambah, ubah, dan hapus (dengan dialog konfirmasi) data kos milik sendiri, serta pembaruan cepat jumlah kamar tersedia. Hak akses ditegakkan di backend melalui Row Level Security (RLS) Supabase.
- **Halaman About**: Menampilkan identitas pembuat (`2415051101 - Jack Rich Loro`) dan batasan versi 1.

## Cara Menjalankan

Konfigurasi Supabase **tidak** disimpan di dalam kode maupun file `.env` yang masuk Git. Berikan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` melalui `--dart-define` saat menjalankan atau mem-build aplikasi (ganti nilai contoh di bawah dengan kredensial proyek Supabase Anda):

```powershell
flutter run --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-anda
```

Untuk build APK rilis produksi dengan konfigurasi Supabase Anda:

```powershell
flutter build apk --release --dart-define=SUPABASE_URL=https://contoh-proyek.supabase.co --dart-define=SUPABASE_ANON_KEY=contoh-anon-key-anda
```

File APK hasil build berada di `build/app/outputs/flutter-apk/app-release.apk` (jangan dimasukkan ke repository Git).

## Batasan Versi 1
- Aplikasi ditargetkan untuk Android; versi 1 belum mencakup pembayaran/booking online, chat dalam aplikasi, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto kos, maupun peta interaktif.
- Pencarian dan filter berjalan pada daftar kos yang dimuat dari Supabase.
