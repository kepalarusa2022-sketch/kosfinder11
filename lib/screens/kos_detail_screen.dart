import 'package:flutter/material.dart';

import '../models/kos.dart';
import '../utils/currency_formatter.dart';

/// Halaman detail informasi satu kos untuk pencari.
class KosDetailScreen extends StatelessWidget {
  const KosDetailScreen({
    super.key,
    required this.kos,
  });

  final Kos kos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusText = kos.isFull ? 'Penuh' : '${kos.kamarTersedia} kamar tersedia';

    return Scaffold(
      appBar: AppBar(title: Text(kos.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            kos.nama,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Chip(label: Text(kos.jenisKos)),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  statusText,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: kos.isFull
                        ? theme.colorScheme.onErrorContainer
                        : theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                backgroundColor: kos.isFull
                    ? theme.colorScheme.errorContainer
                    : theme.colorScheme.secondaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatRupiahPerBulan(kos.hargaPerBulan),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 28),
          _InfoSection(
            icon: Icons.location_on_outlined,
            title: 'Area & Alamat',
            value: kos.alamat.trim().isEmpty
                ? kos.area
                : '${kos.area} — ${kos.alamat}',
          ),
          const SizedBox(height: 16),
          _InfoSection(
            icon: Icons.phone_outlined,
            title: 'Kontak Pemilik',
            value: kos.kontak,
          ),
          const SizedBox(height: 16),
          Text(
            'Fasilitas',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (kos.fasilitas.isEmpty)
            const Text('Belum ada informasi fasilitas.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kos.fasilitas
                  .map((item) => Chip(label: Text(item)))
                  .toList(),
            ),
          const SizedBox(height: 20),
          Text(
            'Deskripsi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            kos.deskripsi.trim().isEmpty
                ? 'Belum ada deskripsi tambahan.'
                : kos.deskripsi,
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
