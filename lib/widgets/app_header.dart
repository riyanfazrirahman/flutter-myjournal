import 'package:flutter/material.dart';
import '../screens/add_edit_screen.dart'; // Pastikan path impor ini benar sesuai struktur foldermu

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isEditPage; // Tambahkan parameter ini untuk mendeteksi halaman

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.isEditPage = false, // Set default false supaya halaman utama tidak perlu menulisnya
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final textDark = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 14, color: textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Tombol Tambah (+) langsung menuju AddEditScreen
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: IconButton(
              // JIKA isEditPage = true -> pakai ikon Close (X), JIKA false -> pakai ikon Add (+)
              icon: Icon(
                isEditPage ? Icons.close : Icons.add,
                color: textDark,
              ),
              onPressed: () {
                if (isEditPage) {
                  // Jika di halaman edit, tombol X berfungsi kembali ke halaman sebelumnya
                  Navigator.pop(context);
                } else {
                  // Jika di halaman utama, tombol + berfungsi membuka AddEditScreen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddEditScreen(),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}