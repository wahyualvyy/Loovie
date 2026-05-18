import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final bool useLottie;
  final String? lottieAsset;

  const EmptyState({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonLabel,
    this.onButtonPressed,
    this.useLottie = false,
    this.lottieAsset,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon or Lottie Animation
            useLottie && lottieAsset != null
                ? SizedBox(
                    width: 120,
                    height: 120,
                    child: Lottie.asset(lottieAsset!, repeat: true),
                  )
                : Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade100,
                    ),
                    child: Icon(icon, size: 64, color: Colors.grey.shade400),
                  ),
            const SizedBox(height: 24),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Subtitle
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  subtitle!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 24),

            // Button
            if (buttonLabel != null && onButtonPressed != null)
              ElevatedButton.icon(
                onPressed: onButtonPressed,
                icon: const Icon(Icons.add),
                label: Text(buttonLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class NoTransactionsEmpty extends StatelessWidget {
  final VoidCallback? onAddTransaction;

  const NoTransactionsEmpty({Key? key, this.onAddTransaction})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'Tidak ada transaksi',
      subtitle: 'Mulai catat pengeluaran dan pemasukan kamu',
      buttonLabel: 'Tambah Transaksi',
      onButtonPressed: onAddTransaction,
    );
  }
}

class NoNotesEmpty extends StatelessWidget {
  final VoidCallback? onAddNote;
  final String noteType;

  const NoNotesEmpty({Key? key, this.onAddNote, this.noteType = 'catatan'})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final icons = {
      'kerja': Icons.work_outline,
      'pribadi': Icons.sticky_note_2_outlined,
      'harian': Icons.calendar_today_outlined,
      'catatan': Icons.note_outlined,
    };

    return EmptyState(
      icon: icons[noteType] ?? Icons.note_outlined,
      title: 'Belum ada $noteType',
      subtitle: 'Buat $noteType baru untuk memulai',
      buttonLabel: 'Buat $noteType',
      onButtonPressed: onAddNote,
    );
  }
}

class NoLocationEmpty extends StatelessWidget {
  final VoidCallback? onRetry;

  const NoLocationEmpty({Key? key, this.onRetry}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.location_off_outlined,
      title: 'Lokasi tidak tersedia',
      subtitle: 'Pastikan izin lokasi sudah aktif',
      buttonLabel: 'Coba Lagi',
      onButtonPressed: onRetry,
    );
  }
}

class NoSearchResultsEmpty extends StatelessWidget {
  final String searchQuery;
  final VoidCallback? onClear;

  const NoSearchResultsEmpty({
    Key? key,
    required this.searchQuery,
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.search_off_outlined,
      title: 'Hasil tidak ditemukan',
      subtitle: 'Tidak ada hasil untuk "$searchQuery"',
      buttonLabel: 'Hapus Filter',
      onButtonPressed: onClear,
    );
  }
}

class NetworkErrorEmpty extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? errorMessage;

  const NetworkErrorEmpty({Key? key, this.onRetry, this.errorMessage})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Koneksi Error',
      subtitle:
          errorMessage ?? 'Terjadi kesalahan, pastikan koneksi internet aktif',
      buttonLabel: 'Coba Lagi',
      onButtonPressed: onRetry,
    );
  }
}
