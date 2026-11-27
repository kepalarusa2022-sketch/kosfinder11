import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/currency_formatter.dart';
import 'kos_form_screen.dart';

/// Halaman pengelolaan daftar kos milik pemilik yang sedang login.
class OwnerKosScreen extends StatefulWidget {
  const OwnerKosScreen({super.key});

  @override
  State<OwnerKosScreen> createState() => _OwnerKosScreenState();
}

class _OwnerKosScreenState extends State<OwnerKosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ownerId = context.read<AuthProvider>().currentUser?.id;
      if (ownerId != null) {
        context.read<KosProvider>().loadOwnerKos(ownerId);
      }
    });
  }

  Future<void> _confirmDelete(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kos?'),
        content: Text('Yakin ingin menghapus "${kos.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            key: Key('confirm_delete_${kos.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<KosProvider>();
    final ok = await provider.deleteKos(kos.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Kos "${kos.nama}" berhasil dihapus.'
              : (provider.actionError ?? 'Gagal menghapus kos.'),
        ),
      ),
    );
  }

  Future<void> _adjustRooms(Kos kos, int delta) async {
    final nextRooms = kos.kamarTersedia + delta;
    if (nextRooms < 0) return;

    final provider = context.read<KosProvider>();
    final ok = await provider.updateKos(kos.copyWith(kamarTersedia: nextRooms));
    if (!mounted || ok) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.actionError ?? 'Gagal memperbarui jumlah kamar.',
        ),
      ),
    );
  }

  Future<void> _openForm([Kos? existingKos]) async {
    context.read<KosProvider>().clearActionError();
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => KosFormScreen(existingKos: existingKos),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kosProvider = context.watch<KosProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kelola Kos Saya')),
        body: const Center(
          child: Text('Silakan masuk sebagai pemilik untuk mengelola kos.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kos Saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: kosProvider.isOwnerLoading
                ? null
                : () => kosProvider.loadOwnerKos(auth.currentUser!.id),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_kos_button'),
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kos'),
      ),
      body: _buildBody(context, kosProvider, auth.currentUser!.id),
    );
  }

  Widget _buildBody(
    BuildContext context,
    KosProvider provider,
    String ownerId,
  ) {
    if (provider.isOwnerLoading && provider.ownerKos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.actionError != null && provider.ownerKos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.actionError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => provider.loadOwnerKos(ownerId),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.ownerKos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Anda belum memiliki data kos.\nKetuk "Tambah Kos" untuk membuat baru.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: provider.ownerKos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final kos = provider.ownerKos[index];
        final statusText =
            kos.isFull ? 'Penuh' : '${kos.kamarTersedia} kamar tersedia';

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kos.nama,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text('${kos.area} • ${formatRupiahPerBulan(kos.hargaPerBulan)}'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kos.isFull
                            ? Theme.of(context).colorScheme.errorContainer
                            : Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: kos.isFull
                                  ? Theme.of(context)
                                      .colorScheme
                                      .onErrorContainer
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      key: Key('decrease_room_${kos.id}'),
                      tooltip: 'Kurangi kamar',
                      onPressed: provider.isSaving || kos.kamarTersedia <= 0
                          ? null
                          : () => _adjustRooms(kos, -1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    IconButton(
                      key: Key('increase_room_${kos.id}'),
                      tooltip: 'Tambah kamar',
                      onPressed:
                          provider.isSaving ? null : () => _adjustRooms(kos, 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      key: Key('edit_kos_${kos.id}'),
                      onPressed:
                          provider.isSaving ? null : () => _openForm(kos),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Ubah'),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      key: Key('delete_kos_${kos.id}'),
                      onPressed: provider.isSaving
                          ? null
                          : () => _confirmDelete(kos),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
