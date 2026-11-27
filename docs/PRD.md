# Product Requirements Document (PRD): KosFinder (v1)

## 1. Masalah & Tujuan Terukur
- **Masalah**: Informasi kos di sekitar kampus tersebar di media sosial/WhatsApp, sehingga pencari sulit membandingkan nominal harga sewa, fasilitas, dan ketersediaan kamar, sementara pemilik kesulitan memperbarui data kos secara terpusat.
- **Tujuan Terukur**:
  1. Pencari dapat melihat daftar kos beserta nominal harga per bulan (`Rp`) dan detailnya tanpa login dalam <= 3 ketukan.
  2. Pencari dapat menyaring kos berdasarkan area/nama dan batas nominal harga maksimal secara konsisten (case-insensitive).
  3. 100% operasi tambah, ubah, dan hapus data kos hanya berhasil dilakukan oleh pemilik sah yang terautentikasi (diverifikasi backend RLS).

## 2. Pengguna
- **Pencari Kos**: Mahasiswa/masyarakat umum yang mencari informasi kos (akses baca **tanpa login**).
- **Pemilik Kos**: Pengelola/pemilik kos yang mempublikasikan dan memperbarui data kosnya (**wajib login**).

## 3. Scope Versi 1
**Masuk (In-Scope):**
- Daftar kos publik (menampilkan nama kos, area, nominal harga per bulan dalam Rupiah, jenis kos, dan status kamar) serta halaman detail kos.
- Pencarian berdasarkan area/nama kos, filter batas nominal harga maksimal (Rp), dan filter fasilitas (`WiFi`, `AC`, `Kamar Mandi Dalam`, `Parkir Motor`, `Dapur`).
- Registrasi, login, dan logout pemilik kos berbasis email & password (Supabase Auth).
- CRUD kos milik sendiri (tambah, ubah, hapus dengan konfirmasi) dan pembaruan jumlah kamar tersedia.
- Halaman About menampilkan identitas pembuat (`2415051101 - Jack Rich Loro`).

**TIDAK Masuk (Out-of-Scope v1):**
- Pembayaran/booking online, fitur chat dalam aplikasi, ulasan dan rating, rekomendasi AI, verifikasi KTP/identitas pemilik, upload foto kos, dan integrasi peta.

## 4. Non-Functional Requirements (NFR)
- **Keamanan**: Hak akses ubah/hapus ditegakkan di backend menggunakan Row Level Security (RLS) Supabase (bukan sekadar menyembunyikan tombol di UI). `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuntikkan via `--dart-define`; `service_role` key dilarang keras ada di kode/aplikasi.
- **Keandalan**: Kegagalan koneksi jaringan atau error backend menampilkan pesan yang jelas dan tombol coba lagi tanpa membuat aplikasi crash.
- **Kemudahan Pakai**: Nominal harga ditampilkan konsisten dalam format Rupiah mulai dari `Rp500.000/bln` (angka bulat, misal `Rp1.500.000/bln`), dan aksi hapus meminta dialog konfirmasi.
- **Performa**: Pencarian dan filter merespons cepat dan akurat dengan data harga bertipe numerik di database.
- **Privasi**: Pencari tidak diminta membuat akun atau menyerahkan data pribadi; hanya email pemilik yang dipakai untuk autentikasi dan nomor kontak kos yang sengaja dipublikasikan pemilik.

## 5. User Stories & Acceptance Criteria

### US01 — Lihat Daftar & Detail Kos (Pencari)
*Sebagai pencari kos, saya ingin melihat daftar kos beserta nominal harga dan membuka halaman detailnya tanpa login, agar saya dapat membandingkan pilihan kos dengan cepat.*
- **US01-AC1 (Daftar & detail normal)**: Given ada data kos di Supabase dan aplikasi terhubung internet, When pencari membuka halaman utama tanpa login lalu mengetuk salah satu kos, Then daftar kos menampilkan nama, area, nominal harga/bulan (`Rp`), dan status kamar, serta halaman detail menampilkan deskripsi, fasilitas, jenis kos, jumlah kamar, dan kontak pemilik.
- **US01-AC2 (Data kosong)**: Given tabel kos di Supabase kosong, When pencari membuka halaman utama, Then aplikasi menampilkan pesan bahwa belum ada data kos (bukan layar kosong atau error).
- **US01-AC3 (Koneksi gagal)**: Given perangkat tidak memiliki koneksi internet, When pencari membuka atau menyegarkan daftar kos, Then aplikasi tidak crash dan menampilkan pesan gagal memuat beserta opsi muat ulang.

### US02 — Cari & Filter Harga/Fasilitas (Pencari)
*Sebagai pencari kos, saya ingin mencari kos berdasarkan area/nama serta menyaring batas nominal harga dan fasilitas, agar saya menemukan kos yang sesuai anggaran dan kebutuhan.*
- **US02-AC1 (Pencarian case-insensitive)**: Given tersedia kos di area `"Singaraja"`, When pencari mengetik `"singaraja"` atau `"Singaraja"` di kolom cari, Then kedua pencarian menampilkan hasil kos yang sama.
- **US02-AC2 (Filter nominal harga maksimal & fasilitas)**: Given terdapat kos seharga `Rp900.000` (berfasilitas `WiFi`) dan `Rp2.500.000`, When pencari mengatur filter harga maksimal `Rp2.000.000` dan memilih `WiFi`, Then kos `Rp900.000` tampil dan kos `Rp2.500.000` tidak tampil.
- **US02-AC3 (Hasil filter kosong)**: Given tidak ada kos yang memenuhi kata kunci/filter harga/fasilitas, When pencari menerapkan pencarian atau filter, Then aplikasi menampilkan pesan hasil tidak ditemukan dan tombol reset filter.

### US03 — Autentikasi Pemilik Kos (Pemilik)
*Sebagai pemilik kos, saya ingin mendaftar, masuk, dan keluar akun, agar hanya saya yang dapat mengelola data kos saya sementara pencari tetap bisa melihat daftar tanpa login.*
- **US03-AC1 (Register & login valid)**: Given pemilik berada di halaman masuk/daftar, When pemilik mendaftar atau masuk dengan email dan password valid, Then sesi pemilik aktif dan akses ke pengelolaan kos milik sendiri terbuka.
- **US03-AC2 (Logout & akses publik tetap jalan)**: Given pemilik sedang login, When pemilik menekan logout, Then sesi berakhir dan daftar kos publik tetap dapat dilihat tanpa login.
- **US03-AC3 (Kredensial salah / koneksi gagal)**: Given pemilik memasukkan password salah atau koneksi terputus, When pemilik mencoba login, Then login ditolak dengan pesan error yang jelas dan aplikasi tidak crash.

### US04 — Kelola Kos Milik Sendiri (Pemilik)
*Sebagai pemilik kos, saya ingin menambah, mengubah, dan menghapus data kos milik saya beserta nominal harganya, agar informasi kos saya selalu akurat dan aman dari perubahan orang lain.*
- **US04-AC1 (Tambah & ubah kos valid)**: Given pemilik A sudah login, When pemilik A mengisi form kos lengkap dengan nominal harga `>= Rp500.000` lalu menyimpan (atau mengubah data kos miliknya), Then data tersimpan di Supabase dan perubahan tampil pada daftar kos.
- **US04-AC2 (Validasi input tidak valid)**: Given pemilik berada di form tambah/ubah kos, When pemilik mengosongkan field wajib atau mengisi nominal harga `< 500.000` atau bukan angka, Then form menolak penyimpanan dan menampilkan pesan validasi pada input terkait.
- **US04-AC3 (Hapus dengan konfirmasi)**: Given pemilik A memilih hapus pada kos miliknya, When pemilik A menyetujui dialog konfirmasi, Then kos terhapus dari Supabase dan hilang dari daftar.
- **US04-AC4 (Pemilik lain ditolak oleh backend)**: Given kos dibuat oleh pemilik A dan pengguna login sebagai pemilik B, When pemilik B mencoba mengubah atau menghapus kos milik pemilik A (baik lewat UI maupun permintaan langsung ke API Supabase), Then operasi ditolak oleh RLS Supabase dan data milik pemilik A tetap tidak berubah.

### US05 — Pembaruan Ketersediaan Kamar (Bonus)
*Sebagai pemilik kos, saya ingin memperbarui jumlah kamar tersedia termasuk status penuh (`0`), agar pencari mengetahui kondisi kamar terkini.*
- **US05-AC1 (Update jumlah kamar)**: Given pemilik mengubah jumlah kamar tersedia pada kos miliknya (misal dari `3` menjadi `1`), When data disimpan, Then detail dan daftar kos di sisi pencari menampilkan jumlah kamar terbaru (`1 kamar tersedia`).
- **US05-AC2 (Kamar nol tampil Penuh)**: Given jumlah kamar tersedia bernilai `0`, When pencari melihat daftar atau detail kos tersebut, Then aplikasi menampilkan label `"Penuh"` (dan bukan angka negatif).

### US06 — Informasi Pembuat (About)
*Sebagai penguji/dosen, saya ingin melihat identitas pembuat aplikasi dan batasan versi 1 di halaman About, agar kepemilikan proyek dapat diverifikasi.*
- **US06-AC1 (Identitas tampil)**: Given pengguna berada di halaman utama, When pengguna membuka halaman About, Then layar menampilkan teks `2415051101 - Jack Rich Loro` serta ringkasan batasan versi 1.

## 6. Keputusan Klarifikasi Final
- Input nominal harga berupa bilangan bulat Rupiah per bulan mulai dari `500000` (tampil sebagai `Rp500.000/bln`, tanpa desimal).
- Nomor kontak pemilik ditampilkan sebagai teks pada halaman detail kos (tanpa membuka aplikasi eksternal di versi 1).

