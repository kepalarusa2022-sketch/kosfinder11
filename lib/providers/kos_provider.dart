import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos publik beserta pencarian dan filter harga/fasilitas.
class KosProvider extends ChangeNotifier {
  KosProvider(this._repository);

  final KosRepository _repository;

  List<Kos> _allKos = const [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  int? _maxHargaPerBulan;
  final Set<String> _selectedFacilities = <String>{};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get maxHargaPerBulan => _maxHargaPerBulan;
  Set<String> get selectedFacilities => Set.unmodifiable(_selectedFacilities);

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _maxHargaPerBulan != null ||
      _selectedFacilities.isNotEmpty;

  /// Daftar kos setelah diterapkan pencarian area/nama dan filter harga/fasilitas.
  List<Kos> get items {
    final query = _searchQuery.trim().toLowerCase();

    return List.unmodifiable(
      _allKos.where((kos) {
        if (query.isNotEmpty) {
          final matchesArea = kos.area.toLowerCase().contains(query);
          final matchesName = kos.nama.toLowerCase().contains(query);
          if (!matchesArea && !matchesName) {
            return false;
          }
        }

        if (_maxHargaPerBulan != null &&
            kos.hargaPerBulan > _maxHargaPerBulan!) {
          return false;
        }

        if (_selectedFacilities.isNotEmpty) {
          final kosFacilitiesLower =
              kos.fasilitas.map((f) => f.toLowerCase()).toSet();
          for (final requiredFacility in _selectedFacilities) {
            if (!kosFacilitiesLower.contains(requiredFacility.toLowerCase())) {
              return false;
            }
          }
        }

        return true;
      }),
    );
  }

  /// Bernilai `true` bila sumber data di backend benar-benar kosong.
  bool get isEmpty => !_isLoading && _errorMessage == null && _allKos.isEmpty;

  /// Bernilai `true` bila data ada tetapi tidak ada yang cocok dengan filter/pencarian.
  bool get isFilterEmpty =>
      !_isLoading &&
      _errorMessage == null &&
      _allKos.isNotEmpty &&
      items.isEmpty;

  /// Mengambil daftar kos publik dari repository tanpa memerlukan login.
  Future<void> loadKos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allKos = await _repository.fetchPublicKos();
    } on KosRepositoryException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat data kos. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengubah kata kunci pencarian area atau nama kos (case-insensitive).
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Mengatur batas nominal harga maksimal per bulan (null berarti semua harga).
  void setMaxHargaPerBulan(int? maxHarga) {
    if (_maxHargaPerBulan == maxHarga) return;
    _maxHargaPerBulan = maxHarga;
    notifyListeners();
  }

  /// Mengaktifkan/menonaktifkan filter satu fasilitas.
  void toggleFacility(String facility) {
    if (_selectedFacilities.contains(facility)) {
      _selectedFacilities.remove(facility);
    } else {
      _selectedFacilities.add(facility);
    }
    notifyListeners();
  }

  /// Menghapus seluruh kata kunci pencarian dan filter yang sedang aktif.
  void resetFilters() {
    _searchQuery = '';
    _maxHargaPerBulan = null;
    _selectedFacilities.clear();
    notifyListeners();
  }
}
