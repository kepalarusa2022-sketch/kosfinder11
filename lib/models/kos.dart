/// Daftar fasilitas standar yang tersedia pada filter dan form kos.
const List<String> kDefaultFacilities = [
  'WiFi',
  'AC',
  'Kamar Mandi Dalam',
  'Parkir Motor',
  'Dapur',
];

/// Pilihan jenis penghuni kos pada versi 1.
const List<String> kJenisKosOptions = [
  'Putra',
  'Putri',
  'Campur',
];

/// Nominal harga minimal per bulan sesuai aturan bisnis v1.
const int kMinHargaPerBulan = 500000;

/// Representasi satu data kos dari tabel `public.kos`.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.area,
    required this.alamat,
    required this.hargaPerBulan,
    required this.jenisKos,
    required this.fasilitas,
    required this.kamarTersedia,
    required this.kontak,
    required this.deskripsi,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String nama;
  final String area;
  final String alamat;
  final int hargaPerBulan;
  final String jenisKos;
  final List<String> fasilitas;
  final int kamarTersedia;
  final String kontak;
  final String deskripsi;
  final DateTime? createdAt;

  /// Bernilai `true` bila kamar habis (`0`).
  bool get isFull => kamarTersedia <= 0;

  /// Membentuk objek [Kos] dari JSON/Map baris Supabase.
  factory Kos.fromMap(Map<String, dynamic> map) {
    final rawFacilities = map['fasilitas'] as List<dynamic>? ?? const [];
    final rawCreatedAt = map['created_at'] as String?;

    return Kos(
      id: (map['id'] ?? '').toString(),
      ownerId: (map['owner_id'] ?? '').toString(),
      nama: (map['nama'] ?? '').toString(),
      area: (map['area'] ?? '').toString(),
      alamat: (map['alamat'] ?? '').toString(),
      hargaPerBulan: (map['harga_per_bulan'] as num?)?.toInt() ?? 0,
      jenisKos: (map['jenis_kos'] ?? 'Campur').toString(),
      fasilitas: rawFacilities.map((item) => item.toString()).toList(),
      kamarTersedia: (map['kamar_tersedia'] as num?)?.toInt() ?? 0,
      kontak: (map['kontak'] ?? '').toString(),
      deskripsi: (map['deskripsi'] ?? '').toString(),
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }

  /// Mengubah data kos ke payload JSON untuk operasi tulis ke Supabase.
  Map<String, dynamic> toPayload() {
    return {
      'owner_id': ownerId,
      'nama': nama.trim(),
      'area': area.trim(),
      'alamat': alamat.trim(),
      'harga_per_bulan': hargaPerBulan,
      'jenis_kos': jenisKos,
      'fasilitas': fasilitas,
      'kamar_tersedia': kamarTersedia,
      'kontak': kontak.trim(),
      'deskripsi': deskripsi.trim(),
    };
  }

  /// Membuat salinan [Kos] dengan sebagian nilai yang diperbarui.
  Kos copyWith({
    String? id,
    String? ownerId,
    String? nama,
    String? area,
    String? alamat,
    int? hargaPerBulan,
    String? jenisKos,
    List<String>? fasilitas,
    int? kamarTersedia,
    String? kontak,
    String? deskripsi,
    DateTime? createdAt,
  }) {
    return Kos(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      nama: nama ?? this.nama,
      area: area ?? this.area,
      alamat: alamat ?? this.alamat,
      hargaPerBulan: hargaPerBulan ?? this.hargaPerBulan,
      jenisKos: jenisKos ?? this.jenisKos,
      fasilitas: fasilitas ?? this.fasilitas,
      kamarTersedia: kamarTersedia ?? this.kamarTersedia,
      kontak: kontak ?? this.kontak,
      deskripsi: deskripsi ?? this.deskripsi,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
