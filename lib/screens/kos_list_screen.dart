import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/currency_formatter.dart';
import 'about_screen.dart';
import 'auth_screen.dart';
import 'kos_detail_screen.dart';
import 'owner_kos_screen.dart';

const List<int> _kPriceFilterPresets = [
  500000,
  1000000,
  1500000,
  2000000,
  3000000,
];

/// Halaman utama pencari kos (dapat diakses tanpa login).
class KosListScreen extends StatefulWidget {
  const KosListScreen({super.key});

  @override
  State<KosListScreen> createState() => _KosListScreenState();
}

class _KosListScreenState extends State<KosListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customMaxPriceController =
      TextEditingController();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosProvider>().loadKos();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _customMaxPriceController.dispose();
    super.dispose();
  }

  void _resetAllFilters(KosProvider provider) {
    _searchController.clear();
    _customMaxPriceController.clear();
    provider.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KosProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          if (!auth.isLoggedIn)
            IconButton(
              key: const Key('owner_auth_button'),
              icon: const Icon(Icons.login),
              tooltip: 'Masuk Pemilik',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                );
              },
            )
          else
            IconButton(
              key: const Key('owner_logout_button'),
              icon: const Icon(Icons.logout),
              tooltip: 'Keluar Akun',
              onPressed: auth.isLoading ? null : () => _signOut(auth, provider),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: provider.isLoading ? null : provider.loadKos,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (auth.isLoggedIn) _buildOwnerBanner(context, auth),
          _buildSearchAndFilterHeader(context, provider),
          Expanded(child: _buildBody(context, provider)),
        ],
      ),
    );
  }

  Future<void> _signOut(AuthProvider auth, KosProvider provider) async {
    await auth.signOut();
    provider.clearOwnerData();
  }

  Widget _buildOwnerBanner(BuildContext context, AuthProvider auth) {
    final theme = Theme.of(context);
    final kosProvider = context.read<KosProvider>();
    return Container(
      width: double.infinity,
      color: theme.colorScheme.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Pemilik: ${auth.currentUser?.email ?? ''}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          FilledButton.tonal(
            key: const Key('manage_owner_kos_button'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const OwnerKosScreen()),
              );
            },
            child: const Text('Kelola Kos'),
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed:
                auth.isLoading ? null : () => _signOut(auth, kosProvider),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterHeader(
    BuildContext context,
    KosProvider provider,
  ) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('search_kos_field'),
                    controller: _searchController,
                    onChanged: provider.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari area atau nama kos...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: provider.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  key: const Key('toggle_filter_button'),
                  selected: _showFilters || provider.hasActiveFilters,
                  avatar: const Icon(Icons.tune, size: 18),
                  label: const Text('Filter'),
                  onSelected: (_) {
                    setState(() {
                      _showFilters = !_showFilters;
                    });
                  },
                ),
              ],
            ),
            if (_showFilters) ...[
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Harga Maksimal / Bulan',
                            style: theme.textTheme.labelLarge,
                          ),
                          if (provider.hasActiveFilters)
                            TextButton(
                              onPressed: () => _resetAllFilters(provider),
                              child: const Text('Bersihkan'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('Semua'),
                            selected: provider.maxHargaPerBulan == null,
                            onSelected: (_) {
                              _customMaxPriceController.clear();
                              provider.setMaxHargaPerBulan(null);
                            },
                          ),
                          for (final preset in _kPriceFilterPresets)
                            ChoiceChip(
                              label: Text('<= ${formatRupiah(preset)}'),
                              selected: provider.maxHargaPerBulan == preset,
                              onSelected: (_) {
                                _customMaxPriceController.clear();
                                provider.setMaxHargaPerBulan(preset);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        key: const Key('custom_max_price_field'),
                        controller: _customMaxPriceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText:
                              'Atau ketik batas nominal Rp (misal 2000000)',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          final parsed = int.tryParse(value.trim());
                          provider.setMaxHargaPerBulan(
                            parsed != null && parsed >= kMinHargaPerBulan
                                ? parsed
                                : null,
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Fasilitas',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: kDefaultFacilities.map((facility) {
                          final selected =
                              provider.selectedFacilities.contains(facility);
                          return FilterChip(
                            label: Text(facility),
                            selected: selected,
                            onSelected: (_) =>
                                provider.toggleFacility(facility),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, KosProvider provider) {
    if (provider.isLoading && provider.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && provider.items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: provider.loadKos,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.home_work_outlined, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'Belum ada data kos tersedia.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: provider.loadKos,
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.isFilterEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'Tidak ada kos yang sesuai pencarian atau filter.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('empty_reset_filter_button'),
                onPressed: () => _resetAllFilters(provider),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset Filter'),
              ),
            ],
          ),
        ),
      );
    }

    final listView = RefreshIndicator(
      onRefresh: provider.loadKos,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final kos = provider.items[index];
          return _KosCard(
            kos: kos,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => KosDetailScreen(kos: kos),
                ),
              );
            },
          );
        },
      ),
    );

    if (provider.errorMessage == null) {
      return listView;
    }

    final theme = Theme.of(context);
    return Column(
      children: [
        Material(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off,
                  size: 18,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: provider.loadKos,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: listView),
      ],
    );
  }
}

class _KosCard extends StatelessWidget {
  const _KosCard({
    required this.kos,
    required this.onTap,
  });

  final Kos kos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusText =
        kos.isFull ? 'Penuh' : '${kos.kamarTersedia} kamar tersedia';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      kos.nama,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(kos.jenisKos),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      kos.area,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatRupiahPerBulan(kos.hargaPerBulan),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: kos.isFull
                          ? theme.colorScheme.errorContainer
                          : theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: kos.isFull
                            ? theme.colorScheme.onErrorContainer
                            : theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
