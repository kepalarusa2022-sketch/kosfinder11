# AGENTS.md — Aturan Kerja Agen AI (KosFinder)

## 1. Konteks Proyek & Dokumen Acuan
Proyek **KosFinder** adalah aplikasi mobile Android (Flutter) dengan backend Supabase.
Seluruh pekerjaan mengacu pada dokumen berikut:
- `docs/PRD.md` — masalah, scope v1, NFR, user story (`US01`–`US06`), dan acceptance criteria (`AC`).
- `docs/ARCHITECTURE.md` — arsitektur `Screen - Provider - Repository - Supabase`, skema database, konfigurasi, dan daftar package.
- `docs/TASKS.md` — daftar task per vertical slice beserta file yang boleh diubah dan cara ujinya.

## 2. Cara Kerja Agen
- Kerjakan **satu task per permintaan** sesuai ID di `docs/TASKS.md`.
- **Jangan mengubah file di luar daftar file task** yang sedang dikerjakan.
- Rencanakan terlebih dahulu sebelum perubahan besar; pilih **solusi paling sederhana** yang memenuhi PRD.
- **Jangan menambah fitur di luar scope v1** dan **jangan menambah package baru** di `pubspec.yaml` tanpa persetujuan SE.

## 3. Teknologi
- **Frontend**: Flutter (Android)
- **State Management**: `provider`
- **Backend**: Supabase (PostgreSQL, Auth, Row Level Security)

## 4. Aturan Keamanan
- Tidak ada URL rahasia, API key, atau password yang ditulis langsung di kode, komentar, atau repository.
- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` hanya dibaca melalui `--dart-define`.
- `service_role` key **tidak pernah** dipakai di aplikasi maupun disimpan di repository.
- Hak akses baca/tulis/ubah/hapus ditegakkan di backend melalui **Row Level Security (RLS)** Supabase, bukan hanya menyembunyikan tombol di UI.

## 5. Aturan Git
- Satu task (atau satu dokumen) = **satu commit**.
- Pesan commit wajib menyebut ID task atau tipe dokumen (contoh: `T03: daftar dan detail kos (US01-AC1)`).
- Commit hanya dilakukan setelah SE memeriksa hasil dan memberi persetujuan.

## 6. Definition of Done (DoD)
Sebuah task dinyatakan selesai hanya jika:
1. `flutter analyze` bersih (0 error/warning baru).
2. `flutter test` seluruh unit/widget test lulus.
3. Aplikasi dijalankan dan diuji di device/emulator sesuai AC task.
4. Agen melaporkan perubahan secara ringkas serta menyebut bagian apa saja yang belum teruji.

## 7. Identitas Pembuat
Tampilkan NIM dan Nama pembuat di halaman **About** aplikasi:
`2415051101 - Jack Rich Loro`
