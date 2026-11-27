# Arsitektur Teknis: KosFinder (v1)

## 1. Pola Komponen (`Screen - Provider - Repository - Supabase`)
Aplikasi menggunakan arsitektur 4 lapis sederhana tanpa layer tambahan yang tidak dibutuhkan PRD:
1. **Screen (`lib/screens/`)**: Menampilkan UI, menangkap input pengguna, merender state loading/error/kosong/data dari Provider, tanpa memanggil Supabase langsung. *(US01–US06)*
2. **Provider (`lib/providers/`)**: Menyimpan state UI (`ChangeNotifier`), menjalankan validasi ringan/filtering di sisi client bila perlu, dan memanggil Repository. *(US01–US05)*
3. **Repository (`lib/repositories/`)**: Abstraksi akses data ke `SupabaseClient` (query tabel `kos`, operasi Auth, pemetaan model `Kos`). Memudahkan unit test dengan repository palsu/mock tanpa jaringan nyata. *(US01–US05)*
4. **Supabase**: Layanan eksternal (Auth email/password + PostgreSQL + RLS). *(US01–US05)*

Model data ditempatkan di `lib/models/kos.dart` dan helper format Rupiah di `lib/utils/currency_formatter.dart`.

## 2. Daftar Layar & Alur Navigasi
- **`KosListScreen` (Halaman Utama — US01, US02, US05)**: Daftar kos publik tanpa login, kolom pencarian area/nama, panel filter batas nominal harga maksimal (mulai `Rp500.000/bln`) & fasilitas, ikon menuju `AboutScreen`, serta tombol akun menuju `AuthScreen` / `OwnerKosScreen`.
- **`KosDetailScreen` (US01, US05)**: Menampilkan nama, area, alamat, nominal harga/bln, jenis kos, jumlah kamar (atau badge `"Penuh"` bila `0`), fasilitas, deskripsi, dan kontak pemilik.
- **`AuthScreen` (US03)**: Form login dan register pemilik (email & password).
- **`OwnerKosScreen` (US04, US05)**: Daftar kos milik pemilik yang sedang login beserta tombol tambah, ubah, hapus (dengan dialog konfirmasi), dan logout.
- **`KosFormScreen` (US04, US05)**: Form tambah/ubah kos milik sendiri (validasi nominal harga `>= 500000`, kamar `>= 0`, field wajib).
- **`AboutScreen` (US06)**: Menampilkan `2415051101 - Jack Rich Loro` dan batasan versi 1.

Alur navigasi: `KosListScreen` -> `KosDetailScreen` | `AboutScreen` | `AuthScreen` -> `OwnerKosScreen` -> `KosFormScreen`.

## 3. Rencana Database (`public.kos`)
Satu tabel utama `public.kos` (merelasikan ke `auth.users` bawaan Supabase):
- `id` (`uuid`, PK, default `gen_random_uuid()`)
- `owner_id` (`uuid`, not null, FK -> `auth.users(id) on delete cascade`)
- `nama` (`text`, not null)
- `area` (`text`, not null)
- `alamat` (`text`, not null, default `''`)
- `harga_per_bulan` (`integer`, not null, `check (harga_per_bulan >= 500000)`) — bertipe angka agar filter & pengurutan akurat
- `jenis_kos` (`text`, not null, `check (jenis_kos in ('Putra', 'Putri', 'Campur'))`)
- `fasilitas` (`text[]`, not null, default `'{}'`)
- `kamar_tersedia` (`integer`, not null, default `1`, `check (kamar_tersedia >= 0)`)
- `kontak` (`text`, not null)
- `deskripsi` (`text`, not null, default `''`)
- `created_at` / `updated_at` (`timestamptz`, not null, default `now()`)

**Aturan Akses (RLS pada `public.kos`)**:
- **Lihat (`SELECT`)**: Publik (`anon` dan `authenticated`) boleh membaca semua baris kos. *(US01, US02, US03-AC2)*
- **Tambah (`INSERT`)**: Hanya pengguna login (`authenticated`) dengan `auth.uid() = owner_id`. *(US04-AC1)*
- **Ubah (`UPDATE`)**: Hanya pemilik baris (`auth.uid() = owner_id`) untuk pengecekan baris lama & baru. *(US04-AC1, US04-AC4, US05-AC1)*
- **Hapus (`DELETE`)**: Hanya pemilik baris (`auth.uid() = owner_id`). *(US04-AC3, US04-AC4)*

## 4. Konfigurasi & Rilis
- **Konfigurasi**: `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca lewat `String.fromEnvironment('SUPABASE_URL')` dan `String.fromEnvironment('SUPABASE_ANON_KEY')` via `--dart-define` saat `flutter run` / `flutter build`. Tidak ada key di kode atau `.env` yang masuk Git.
- **Rilis**: Build APK Android dengan `flutter build apk --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` (atau `--debug` jika signing belum disiapkan), beri tag `v0.1.0`, lalu unggah file APK ke **GitHub Releases** (file APK tidak di-commit ke Git).

## 5. Package yang Dibutuhkan
| Package | Alasan | Story Terkait |
|---|---|---|
| `provider` | State management ringan berbasis `ChangeNotifier` sesuai pola Screen–Provider–Repository | US01–US05 |
| `supabase_flutter` | SDK resmi Supabase untuk autentikasi pemilik dan query tabel `kos` dengan RLS | US01–US05 |
