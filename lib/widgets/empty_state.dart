import 'package:flutter/material.dart';

/// StatelessWidget: Empty state when tidak ada tugas
class EmptyState extends StatelessWidget {
  const EmptyState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt_outlined, size: 72, color: isDark ? Colors.white70 : Colors.indigo),
            const SizedBox(height: 12),
            Text('Tidak ada tugas', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Tekan tombol "Tambah" untuk membuat tugas baru.', textAlign: TextAlign.center),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}