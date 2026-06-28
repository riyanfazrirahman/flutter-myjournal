import 'package:flutter/material.dart';
import 'package:my_journal/screens/add_edit_screen.dart';
import 'package:my_journal/screens/journal_notifier.dart';

import '../database/database_helper.dart';
import '../models/journal.dart';
import '../models/mood.dart';
import '../widgets/app_header.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Journal> _recentJournals = [];
  bool _isLoading = true;
  int _streakCount = 0;
  int _totalEntries = 0;

  @override
  void initState() {
    super.initState();
    // Subscribe ke notifier global — refresh otomatis saat data berubah dari screen mana pun
    JournalNotifier.instance.addListener(_loadDashboardData);
    _loadDashboardData();
  }

  @override
  void dispose() {
    // Wajib unsubscribe agar tidak ada memory leak
    JournalNotifier.instance.removeListener(_loadDashboardData);
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    final data = await DatabaseHelper.instance.getAllJournals();

    if (!mounted) return;
    setState(() {
      _recentJournals = data.take(3).toList();
      _totalEntries = data.length;
      _streakCount = _calculateLongestStreak(data);
      _isLoading = false;
    });
  }

  /// Menghitung streak (hari berturut-turut) terpanjang dari seluruh riwayat jurnal.
  /// Contoh: jurnal di tgl 1, 2, 3 Jun → streak 3. Lalu 10, 11 Jun → streak tetap 3.
  int _calculateLongestStreak(List<Journal> journals) {
    if (journals.isEmpty) return 0;

    // Ambil semua tanggal unik (abaikan jam/menit), lalu sort ascending
    final uniqueDates = journals
        .map((j) => DateTime(j.date.year, j.date.month, j.date.day))
        .toSet()
        .toList()
      ..sort();

    int longestStreak = 1;
    int currentStreak = 1;

    for (int i = 1; i < uniqueDates.length; i++) {
      final diff = uniqueDates[i].difference(uniqueDates[i - 1]).inDays;

      if (diff == 1) {
        // Hari berturut-turut → lanjutkan streak
        currentStreak++;
        if (currentStreak > longestStreak) longestStreak = currentStreak;
      } else {
        // Ada jeda → reset streak ke 1
        currentStreak = 1;
      }
    }

    return longestStreak;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final textDark = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          child: ListView(
            children: [
              const AppHeader(
                title: 'Jurnal',
                subtitle: 'Ringkas, rapi, dan privat.',
              ),
              const SizedBox(height: 8),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- BANNER HARI INI ---
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Hari ini',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Sabtu, 27 Juni',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Mulai menulis 2 menit saja.',
                                  style: TextStyle(fontSize: 14, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),

                          // --- TOMBOL TULIS ---
                          ElevatedButton(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddEditScreen(),
                                ),
                              );
                              // Notifikasi global — semua screen ikut refresh
                              if (result == true) {
                                JournalNotifier.instance.notify();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: isDark ? Colors.black : Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Tulis',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --- STATS CARDS ---
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard('Streak', _streakCount.toString(), colorScheme.surface, textDark, textMuted, isDark),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildStatCard('Total entri', _totalEntries.toString(), colorScheme.surface, textDark, textMuted, isDark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // --- ENTRI TERBARU ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Entri terbaru',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_recentJournals.isEmpty)
                            Text(
                              'Belum ada entri. Tekan tombol "Tulis".',
                              style: TextStyle(color: textMuted, height: 1.5),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _recentJournals.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final journal = _recentJournals[index];

                                final matchingMood = Mood.defaultMoods.firstWhere(
                                      (m) => m.label == journal.moodLabel,
                                  orElse: () => Mood(label: 'Biasa Saja', emoji: '😐', color: Colors.grey),
                                );

                                return InkWell(
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddEditScreen(journal: journal),
                                      ),
                                    );
                                    // Notifikasi global — semua screen ikut refresh
                                    if (result == true) {
                                      JournalNotifier.instance.notify();
                                    }
                                  },
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: textMuted.withValues(alpha: 0.05),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          matchingMood.emoji,
                                          style: const TextStyle(fontSize: 24),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              journal.title,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: textDark,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              journal.content,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(color: textMuted),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(Icons.chevron_right, color: textMuted, size: 20),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color surfaceColor, Color textDark, Color textMuted, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 14, color: textMuted, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textDark),
          ),
        ],
      ),
    );
  }
}