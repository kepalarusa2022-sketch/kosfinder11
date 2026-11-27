import 'package:flutter/foundation.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Mengelola state daftar kos publik, pencarian/filter, serta CRUD kos pemilik.
class KosProvider extends ChangeNotifier {
  KosProvider(this._repository);

  final KosRepository _repository;

  List<Kos> _allKos = const [];
  List<Kos> _ownerKos = const [];
  bool _isLoading = false;
  bool _isOwnerLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _actionError;

  String _searchQuery = '';
  int? _maxHargaPerBulan;
  final Set<String> _selectedFacilities = <String>{};

  bool get isLoading => _isLoading;
  bool get isOwnerLoading => _isOwnerLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;
  String get searchQuery => _searchQuery;
  int? get maxHargaPerBulan => _maxHargaPerBulan;
  Set<String> get selectedFacilities => Set.unmodifiable(_selectedFacilities);
  List<Kos> get ownerKos => List.unmodifiable(_ownerKos);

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

  KosManageRepository? get _manageRepo {
    final repo = _repository;
    return repo is KosManageRepository ? repo : null;
  }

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

  /// Mengambil daftar kos milik [ownerId] untuk halaman kelola pemilik.
  Future<void> loadOwnerKos(String ownerId) async {
    final repo = _manageRepo;
    if (repo == null) return;

    _isOwnerLoading = true;
    _actionError = null;
    notifyListeners();

    try {
      _ownerKos = await repo.fetchOwnerKos(ownerId);
    } on KosRepositoryException catch (error) {
      _actionError = error.message;
    } catch (_) {
      _actionError = 'Gagal memuat daftar kos milik Anda.';
    } finally {
      _isOwnerLoading = false;
      notifyListeners();
    }
  }

  /// Menyimpan data kos baru dan memperbarui daftar pemilik serta daftar publik.
  Future<bool> createKos(Kos kos) async {
    final repo = _manageRepo;
    if (repo == null) return false;

    _isSaving = true;
    _actionError = null;
    notifyListeners();

    try {
      final created = await repo.createKos(kos);
      _ownerKos = [created, ..._ownerKos];
      _allKos = [created, ..._allKos];
      return true;
    } on KosRepositoryException catch (error) {
      _actionError = error.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal menambah data kos.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Memperbarui data kos dan menyinkronkan daftar pemilik serta daftar publik.
  Future<bool> updateKos(Kos kos) async {
    final repo = _manageRepo;
    if (repo == null) return false;

    _isSaving = true;
    _actionError = null;
    notifyListeners();

    try {
      final updated = await repo.updateKos(kos);
      _ownerKos = _ownerKos
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      _allKos = _allKos
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      return true;
    } on KosRepositoryException catch (error) {
      _actionError = error.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal memperbarui data kos.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Menghapus data kos dan menyinkronkan daftar pemilik serta daftar publik.
  Future<bool> deleteKos(String id) async {
    final repo = _manageRepo;
    if (repo == null) return false;

    _isSaving = true;
    _actionError = null;
    notifyListeners();

    try {
      await repo.deleteKos(id);
      _ownerKos = _ownerKos.where((item) => item.id != id).toList();
      _allKos = _allKos.where((item) => item.id != id).toList();
      return true;
    } on KosRepositoryException catch (error) {
      _actionError = error.message;
      return false;
    } catch (_) {
      _actionError = 'Gagal menghapus data kos.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Mengosongkan state khusus pemilik saat logout.
  void clearOwnerData() {
    _ownerKos = const [];
    _actionError = null;
    notifyListeners();
  }

  void clearActionError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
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
