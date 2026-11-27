import 'package:flutter/material.dart';

/// Halaman About yang menampilkan identitas pembuat dan cakupan versi 1.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KosFinder v1.0',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Aplikasi pencarian informasi kos dan pengelolaan data kos pemilik dengan backend Supabase.',
            ),
            const Divider(height: 32),
            Text(
              'Pembuat',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              '2415051101 - Jack Rich Loro',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Divider(height: 32),
            Text(
              'Batasan Versi 1',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Belum mencakup pembayaran online, chat dalam aplikasi, ulasan/rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, dan peta.',
            ),
          ],
        ),
      ),
    );
  }
}
