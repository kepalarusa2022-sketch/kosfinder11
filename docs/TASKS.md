# Daftar Task: KosFinder (v1)

Aturan: kerjakan satu task per siklus sesuai `AGENTS.md`, tulis unit/widget test, jalankan `flutter analyze` & `flutter test`, uji di HP, lalu commit setelah disetujui SE.

## Slice 1 — Daftar, Detail Kos, & About (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T01 | Tambah package (`provider`, `supabase_flutter`), konfigurasi `--dart-define`, dan panduan `README.md` | NFR Keamanan (`--dart-define`) | `pubspec.yaml`, `pubspec.lock`, `lib/config/supabase_config.dart`, `lib/main.dart`, `README.md`, `test/widget_test.dart` | `flutter analyze`, `flutter test`, jalankan dengan `--dart-define` | Selesai |
| T02 | Buat model `Kos`, formatter Rupiah (`>= Rp500.000/bln`), dan `KosRepository` (baca publik) | `US01-AC1`, `US01-AC2`, `US01-AC3` | `lib/models/kos.dart`, `lib/utils/currency_formatter.dart`, `lib/repositories/kos_repository.dart`, `test/kos_model_test.dart` | Unit test parsing model, format `Rp`, & error repository | Selesai |
| T03 | Buat `KosProvider`, `KosListScreen`, `KosDetailScreen`, dan `AboutScreen` (`2415051101 - Jack Rich Loro`) | `US01-AC1`..`AC3`, `US06-AC1` | `lib/providers/kos_provider.dart`, `lib/screens/kos_list_screen.dart`, `lib/screens/kos_detail_screen.dart`, `lib/screens/about_screen.dart`, `lib/main.dart`, `test/kos_list_widget_test.dart` | Widget test & uji di HP: daftar tampil, detail terbuka, offline ada pesan, About tampil | Selesai |

## Slice 2 — Pencarian & Filter Nominal Harga/Fasilitas (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T04 | Tambah pencarian area/nama (case-insensitive) serta filter harga maksimal & fasilitas | `US02-AC1`, `US02-AC2`, `US02-AC3` | `lib/providers/kos_provider.dart`, `lib/screens/kos_list_screen.dart`, `test/kos_filter_test.dart` | Unit test `"singaraja"`/`"Singaraja"`, filter maks `Rp2.000.000`, hasil kosong + reset; uji di HP | Selesai |

## Slice 3 — Autentikasi Pemilik Kos (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T05 | Buat `AuthRepository` dan `AuthProvider` (register, login, logout via Supabase Auth) | `US03-AC1`, `US03-AC2`, `US03-AC3` | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `test/auth_provider_test.dart` | Unit test register/login/logout & error kredensial salah | Selesai |
| T06 | Buat `AuthScreen` dan tombol akun di `KosListScreen` (pencari tetap bisa lihat tanpa login) | `US03-AC1`, `US03-AC2`, `US03-AC3` | `lib/screens/auth_screen.dart`, `lib/screens/kos_list_screen.dart`, `lib/main.dart`, `test/auth_screen_test.dart` | Widget test & uji di HP: register, login, logout, akses daftar tanpa login | Selesai |

## Slice 4 — Tambah, Ubah, Hapus Kos Milik Sendiri (Wajib)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T07 | Tambah operasi `createKos`, `updateKos`, `deleteKos`, dan `fetchOwnerKos` di repository & provider | `US04-AC1`, `US04-AC3`, `US04-AC4` | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/kos_crud_test.dart` | Unit test CRUD & penanganan error saat ditolak RLS | Selesai |
| T08 | Buat `OwnerKosScreen` (konfirmasi hapus) dan `KosFormScreen` (validasi harga `>= 500000`) | `US04-AC1`..`AC4` | `lib/screens/owner_kos_screen.dart`, `lib/screens/kos_form_screen.dart`, `lib/screens/kos_list_screen.dart`, `lib/screens/auth_screen.dart`, `test/kos_form_test.dart` | Widget test & uji di HP dengan **2 akun (A & B)**: A CRUD sukses, B ditolak ubah/hapus milik A | Selesai |

## Slice 5 — Ketersediaan Kamar (Bonus)
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T09 | Pembaruan cepat `kamar_tersedia >= 0` & tampilan badge `"Penuh"` saat kamar = `0` | `US05-AC1`, `US05-AC2` | `lib/screens/kos_list_screen.dart`, `lib/screens/kos_detail_screen.dart`, `lib/screens/owner_kos_screen.dart`, `lib/screens/kos_form_screen.dart`, `test/kos_availability_test.dart` | Widget test & uji di HP: ubah kamar ke `0`, cek daftar & detail tampil `"Penuh"` | Selesai |
