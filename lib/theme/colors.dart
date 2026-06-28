import 'package:flutter/material.dart';

class AppColors {
  // --- LIGHT MODE COLORS (Sesuai Gambar) ---
  static const Color primaryLight = Color(0xFF7265FF);      // Ungu tombol "Tulis"
  static const Color secondaryLight = Color(0xFFE8E9FF);    // Ungu muda banner "Hari ini"
  static const Color surfaceLight = Colors.white;           // Kartu-kartu & Bottom Nav
  static const Color backgroundLight = Color(0xFFF7F8FA);   // Background dasar aplikasi

  // Tambahan teks untuk Light Mode (bisa dipanggil langsung di widget)
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);

  // --- DARK MODE COLORS (Opsi Pendukung) ---
  static const Color primaryDark = Color(0xFF9489FF);       // Ungu lebih terang untuk dark mode
  static const Color secondaryDark = Color(0xFF2E2B5C);     // Ungu redup untuk banner
  static const Color surfaceDark = Color(0xFF1E1E24);       // Kartu gelap
  static const Color backgroundDark = Color(0xFF121214);    // Background dasar gelap

  static const Color textLight = Color(0xFFF1F5F9);
  static const Color textMutedDark = Color(0xFF94A3B8);

  // Mood Colors (Bisa disesuaikan dengan selera)
  static const Color moodExcited = Color(0xFFFFD700); // Emas
  static const Color moodHappy = Color(0xFF4CAF50); // Hijau
  static const Color moodNeutral = Color(0xFF2196F3); // Biru
  static const Color moodSad = Color(0xFF9E9E9E); // Abu-abu
  static const Color moodAngry = Color(0xFFF44336); // Merah
}
