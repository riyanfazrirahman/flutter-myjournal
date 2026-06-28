import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Warna adaptif mengikuti mode tema
    final bgNav = isDark ? const Color(0xFF1E1E24) : Colors.white;
    final borderNav = isDark ? const Color(0xFF2E2B5C) : Colors.grey.shade100;

    return Container(
      decoration: BoxDecoration(
        color: bgNav,
        border: Border(top: BorderSide(color: borderNav, width: 1)),
      ),
      // Atur padding bawah agak longgar agar pas di layar ber-notch/gesture bar
      padding: const EdgeInsets.only(top: 10, bottom: 14, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Gunakan Expanded agar semua item membagi ruang sama rata secara adil
          Expanded(child: _buildNavItem(0, Icons.home_rounded, 'Utama', isDark)),
          Expanded(child: _buildNavItem(1, Icons.assignment_rounded, 'Harian', isDark)),
          Expanded(child: _buildNavItem(2, Icons.calendar_today_rounded, 'Bulanan', isDark)),
          Expanded(child: _buildNavItem(3, Icons.bar_chart_rounded, 'Insight', isDark)),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, bool isDark) {
    final isSelected = currentIndex == index;

    // Definisikan warna teks & ikon aktif/nonaktif sesuai mock-up gambar
    final activeColor = const Color(0xFF2E2A75); // Ungu gelap teks utama
    final activeBg = const Color(0xFFE8E9FF);    // Ungu muda soft untuk kapsul aktif
    final inactiveColor = const Color(0xFF64748B); // Warna teks redup (textMuted)

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pembungkus Kapsul (Hanya membungkus Ikon + Teks secara rapat, tidak ditarik memanjang)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: isSelected
                ? BoxDecoration(
              color: activeBg,
              borderRadius: BorderRadius.circular(16),
            )
                : const BoxDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? activeColor : inactiveColor,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}