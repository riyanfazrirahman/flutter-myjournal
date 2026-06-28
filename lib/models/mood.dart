import 'package:flutter/material.dart';
import '../theme/colors.dart';

class Mood {
  final String label;
  final String emoji;
  final Color color;

  Mood({required this.label, required this.emoji, required this.color});

  // Daftar mood bawaan aplikasi
  static List<Mood> get defaultMoods => [
    Mood(label: 'Sangat Senang', emoji: '🤩', color: AppColors.moodExcited),
    Mood(label: 'Senang', emoji: '🙂', color: AppColors.moodHappy),
    Mood(label: 'Biasa Saja', emoji: '😐', color: AppColors.moodNeutral),
    Mood(label: 'Sedih', emoji: '😢', color: AppColors.moodSad),
    Mood(label: 'Marah', emoji: '😡', color: AppColors.moodAngry),
  ];
}
