import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/currency_formatter.dart';

/// Form tambah atau ubah data kos milik pemilik yang sedang login.
class KosFormScreen extends StatefulWidget {
  const KosFormScreen({
    super.key,
    this.existingKos,
  });

  final Kos? existingKos;

  @override
  State<KosFormScreen> createState() => _KosFormScreenState();
}

class _KosFormScreenState extends State<KosFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _areaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _hargaController;
  late final TextEditingController _kamarController;
  late final TextEditingController _kontakController;
  late final TextEditingController _deskripsiController;

  late String _jenisKos;
  late Set<String> _selectedFacilities;

  bool get _isEditMode => widget.existingKos != null;

  @override
  void initState() {
    super.initState();
    final kos = widget.existingKos;
    _namaController = TextEditingController(text: kos?.nama ?? '');
    _areaController = TextEditingController(text: kos?.area ?? '');
    _alamatController = TextEditingController(text: kos?.alamat ?? '');
    _hargaController = TextEditingController(
      text: kos != null ? kos.hargaPerBulan.toString() : '',
    );
    _kamarController = TextEditingController(
      text: kos != null ? kos.kamarTersedia.toString() : '1',
    );
    _kontakController = TextEditingController(text: kos?.kontak ?? '');
    _deskripsiController = TextEditingController(text: kos?.deskripsi ?? '');
    _jenisKos = kos?.jenisKos ?? kJenisKosOptions.first;
    _selectedFacilities = {...?kos?.fasilitas};
  }

  @override
  void dispose() {
    _namaController.dispose();
    _areaController.dispose();
    _alamatController.dispose();
    _hargaController.dispose();
    _kamarController.dispose();
    _kontakController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final ownerId = auth.currentUser?.id;
    if (ownerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan masuk sebagai pemilik dulu.')),
      );
      return;
    }

    final kosProvider = context.read<KosProvider>();
    final kos = Kos(
      id: widget.existingKos?.id ?? '',
      ownerId: widget.existingKos?.ownerId ?? ownerId,
      nama: _namaController.text.trim(),
      area: _areaController.text.trim(),
      alamat: _alamatController.text.trim(),
      hargaPerBulan: int.parse(_hargaController.text.trim()),
      jenisKos: _jenisKos,
      fasilitas: _selectedFacilities.toList(),
      kamarTersedia: int.parse(_kamarController.text.trim()),
      kontak: _kontakController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
    );

    final ok = _isEditMode
        ? await kosProvider.updateKos(kos)
        : await kosProvider.createKos(kos);

    if (!mounted || !ok) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditMode
              ? 'Data kos berhasil diperbarui.'
              : 'Kos baru berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final kosProvider = context.watch<KosProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Data Kos' : 'Tambah Kos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('kos_nama_field'),
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Nama kos wajib diisi.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('kos_area_field'),
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Area / Kecamatan *',
                  hintText: 'Contoh: Singaraja',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Area wajib diisi.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('kos_alamat_field'),
                controller: _alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat Lengkap',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('kos_harga_field'),
                controller: _hargaController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Harga per Bulan (Rp) *',
                  hintText: 'Minimal ${formatRupiah(kMinHargaPerBulan)}',
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  final parsed = int.tryParse((v ?? '').trim());
                  if (parsed == null) {
                    return 'Masukkan nominal harga dalam angka.';
                  }
                  if (parsed < kMinHargaPerBulan) {
                    return 'Harga minimal ${formatRupiah(kMinHargaPerBulan)}/bulan.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('kos_jenis_dropdown'),
                initialValue: _jenisKos,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kos *',
                  border: OutlineInputBorder(),
                ),
                items: kJenisKosOptions
                    .map(
                      (jenis) => DropdownMenuItem<String>(
                        value: jenis,
                        child: Text(jenis),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _jenisKos = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('kos_kamar_field'),
                      controller: _kamarController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Kamar Tersedia *',
                        hintText: 'Isi 0 jika penuh',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final parsed = int.tryParse((v ?? '').trim());
                        if (parsed == null || parsed < 0) {
                          return 'Jumlah kamar harus angka >= 0.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const Key('form_decrease_room'),
                    tooltip: 'Kurangi kamar',
                    onPressed: () {
                      final current =
                          int.tryParse(_kamarController.text.trim()) ?? 0;
                      if (current > 0) {
                        _kamarController.text = (current - 1).toString();
                      }
                    },
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    key: const Key('form_increase_room'),
                    tooltip: 'Tambah kamar',
                    onPressed: () {
                      final current =
                          int.tryParse(_kamarController.text.trim()) ?? 0;
                      _kamarController.text = (current + 1).toString();
                    },
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('kos_kontak_field'),
                controller: _kontakController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP / WhatsApp Pemilik *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final text = (v ?? '').trim();
                  if (text.isEmpty) {
                    return 'Nomor kontak wajib diisi.';
                  }
                  if (text.length < 9) {
                    return 'Nomor kontak minimal 9 karakter.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Fasilitas', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: kDefaultFacilities.map((facility) {
                  final selected = _selectedFacilities.contains(facility);
                  return FilterChip(
                    label: Text(facility),
                    selected: selected,
                    onSelected: (isSelected) {
                      setState(() {
                        if (isSelected) {
                          _selectedFacilities.add(facility);
                        } else {
                          _selectedFacilities.remove(facility);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('kos_deskripsi_field'),
                controller: _deskripsiController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tambahan',
                  border: OutlineInputBorder(),
                ),
              ),
              if (kosProvider.actionError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    kosProvider.actionError!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                key: const Key('kos_submit_button'),
                onPressed: kosProvider.isSaving ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: kosProvider.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditMode ? 'Simpan Perubahan' : 'Simpan Kos'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
