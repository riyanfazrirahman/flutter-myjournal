import '../models/journal.dart';
// Perubahan tambahan di StatisticsService untuk Kata & Tag
class StatisticsService {
  // (Fungsi 1, 2, dan 3 milikmu tetap sama)
  static int getTotalEntries(List<Journal> journals) => journals.length;

  static int calculateStreak(List<Journal> journals) {
    if (journals.isEmpty) return 0;
    final uniqueDates = journals.map((j) => DateTime(j.date.year, j.date.month, j.date.day)).toSet().toList()..sort((a, b) => b.compareTo(a));
    int streak = 0;
    DateTime today = DateTime.now();
    DateTime checkDate = DateTime(today.year, today.month, today.day);
    if (uniqueDates.first.isBefore(checkDate.subtract(const Duration(days: 1)))) return 0;
    if (uniqueDates.first.isAtSameMomentAs(checkDate.subtract(const Duration(days: 1)))) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }
    for (var date in uniqueDates) {
      if (date.isAtSameMomentAs(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(checkDate)) {
        break;
      }
    }
    return streak;
  }

  static Map<String, double> calculateMoodPercentages(List<Journal> journals) {
    if (journals.isEmpty) return {};
    final Map<String, int> moodCounts = {};
    for (var j in journals) {
      moodCounts[j.moodLabel] = (moodCounts[j.moodLabel] ?? 0) + 1;
    }
    final Map<String, double> percentages = {};
    moodCounts.forEach((mood, count) {
      percentages[mood] = count / journals.length; // Menggunakan rasio 0.0 - 1.0 untuk LinearProgressIndicator
    });
    return percentages;
  }

  // 4. Tambahan: Menghitung rata-rata atau total kata unik dari konten jurnal
  static int calculateTotalWords(List<Journal> journals) {
    if (journals.isEmpty) return 0;
    int total = 0;
    for (var j in journals) {
      total += j.content.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    }
    return total;
  }

  // 5. Tambahan: Mengambil daftar tag teratas berserta frekuensi kemunculannya
  static List<MapEntry<String, int>> getTopTags(List<Journal> journals) {
    final Map<String, int> tagCounts = {};
    for (var j in journals) {
      for (var tag in j.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }
    final sortedTags = tagCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sortedTags; // Mengembalikan list tag terurut dari yang terbanyak
  }
}