import 'package:flutter/material.dart';
import 'package:my_journal/screens/journal_notifier.dart';
import 'package:my_journal/screens/journal_screen.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart'; // ← TAMBAHKAN package ini

import '../database/database_helper.dart';
import '../models/journal.dart';
import '../widgets/app_header.dart';

class MonthlyScreen extends StatefulWidget {
  const MonthlyScreen({super.key});

  @override
  State<MonthlyScreen> createState() => _MonthlyScreenState();
}

class _MonthlyScreenState extends State<MonthlyScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  List<Journal> _allJournals = [];
  Map<String, List<Journal>> _groupedJournals = {};
  bool _isLoading = true;

  // Set tanggal yang punya aktivitas (untuk marker dot di kalender)
  Set<String> _activeDates = {};

  @override
  void initState() {
    super.initState();
    JournalNotifier.instance.addListener(_loadMonthlyData);
    _loadMonthlyData();
  }

  @override
  void dispose() {
    JournalNotifier.instance.removeListener(_loadMonthlyData);
    super.dispose();
  }

  Future<void> _loadMonthlyData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await DatabaseHelper.instance.getAllJournals();
      if (!mounted) return;
      setState(() {
        _allJournals = data;

        // Bangun set semua tanggal aktif dari SELURUH data (bukan cuma bulan ini)
        // agar dot bisa muncul saat user pindah bulan
        _activeDates = data
            .map((j) => _dateKey(j.date))
            .toSet();

        _groupDataByMonth(_focusedDay);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint("Error load monthly journals: $e");
    }
  }

  // Helper: bikin key "YYYY-M-D" konsisten
  String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _groupDataByMonth(DateTime date) {
    final Map<String, List<Journal>> tempGroup = {};
    final monthlyData = _allJournals
        .where((j) => j.date.year == date.year && j.date.month == date.month);

    for (var journal in monthlyData) {
      final key = _dateKey(journal.date);
      tempGroup.putIfAbsent(key, () => []).add(journal);
    }

    setState(() => _groupedJournals = tempGroup);
  }

  // Dipanggil table_calendar untuk tahu apakah tanggal ini punya event
  List<Journal> _getEventsForDay(DateTime day) {
    final key = _dateKey(day);
    return _groupedJournals[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final textDark = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final surfaceColor = colorScheme.surface;

    final sortedKeys = _groupedJournals.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadMonthlyData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(
                  title: 'Jurnal Bulanan',
                  subtitle: 'Kalender jejak emosi kamu.',
                ),
                const SizedBox(height: 8),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ─── KARTU KALENDER (table_calendar) ─────────────────
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                        ),
                        color: surfaceColor,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                          child: TableCalendar<Journal>(
                            locale: 'id_ID',
                            firstDay: DateTime(2020),
                            lastDay: DateTime(2030),
                            focusedDay: _focusedDay,
                            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),

                            // Sumber event untuk dot marker
                            eventLoader: _getEventsForDay,

                            // Saat user tap tanggal
                            onDaySelected: (selectedDay, focusedDay) {
                              setState(() {
                                _selectedDay = selectedDay;
                                _focusedDay = focusedDay;
                              });
                              // Jika tanggal ini punya jurnal, langsung buka JournalScreen
                              final key = _dateKey(selectedDay);
                              if (_groupedJournals.containsKey(key)) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => JournalScreen(selectedDate: selectedDay),
                                  ),
                                );
                              }
                            },

                            // Saat pindah bulan
                            onPageChanged: (focusedDay) {
                              setState(() => _focusedDay = focusedDay);
                              _groupDataByMonth(focusedDay);
                            },

                            // Tampilan header (navigasi bulan)
                            headerStyle: HeaderStyle(
                              formatButtonVisible: false,
                              titleCentered: true,
                              titleTextStyle: TextStyle(
                                color: textDark,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              leftChevronIcon: Icon(Icons.chevron_left, color: textDark),
                              rightChevronIcon: Icon(Icons.chevron_right, color: textDark),
                              headerPadding: const EdgeInsets.symmetric(vertical: 8),
                            ),

                            // Tampilan nama hari (Sen, Sel, dst)
                            daysOfWeekStyle: DaysOfWeekStyle(
                              weekdayStyle: TextStyle(color: textMuted, fontSize: 12),
                              weekendStyle: TextStyle(color: textMuted, fontSize: 12),
                            ),

                            // Tampilan per-tanggal
                            calendarStyle: CalendarStyle(
                              outsideDaysVisible: false,
                              markersMaxCount: 0, // dot dimatikan, diganti lingkaran custom

                              // Tanggal normal
                              defaultTextStyle: TextStyle(color: textDark, fontSize: 13),
                              weekendTextStyle: TextStyle(color: textDark, fontSize: 13),

                              // Tanggal dipilih → lingkaran primary solid
                              selectedDecoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              selectedTextStyle: TextStyle(
                                color: isDark ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),

                              // Hari ini → lingkaran primary sangat transparan
                              todayDecoration: BoxDecoration(
                                color: colorScheme.primary.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              todayTextStyle: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),

                            // Builder custom: lingkaran soft untuk tanggal aktif
                            calendarBuilders: CalendarBuilders(
                              // defaultBuilder: tanggal biasa yang punya jurnal
                              defaultBuilder: (context, day, focusedDay) {
                                final key = _dateKey(day);
                                final hasJournal = _groupedJournals.containsKey(key);
                                if (!hasJournal) return null; // fallback ke tampilan default

                                return Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(alpha: 0.18),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                );
                              },

                              // todayBuilder: hari ini — bedakan ada/tidak jurnal
                              todayBuilder: (context, day, focusedDay) {
                                final key = _dateKey(day);
                                final hasJournal = _groupedJournals.containsKey(key);

                                return Container(
                                  margin: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: hasJournal
                                        ? colorScheme.primary.withValues(alpha: 0.30)
                                        : colorScheme.primary.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${day.day}',
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ─── DAFTAR HARI ────────────────────────────────────
                      Text(
                        'Ringkasan Aktivitas (${DateFormat('MMMM yyyy', 'id_ID').format(_focusedDay)})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      const SizedBox(height: 12),

                      sortedKeys.isEmpty
                          ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Center(
                          child: Text(
                            'Tidak ada entri di bulan ini.',
                            style: TextStyle(color: textMuted),
                          ),
                        ),
                      )
                          : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: sortedKeys.length,
                        itemBuilder: (context, index) {
                          final dateKey = sortedKeys[index];
                          final journalsOnDay = _groupedJournals[dateKey]!;
                          final firstJournalDate = journalsOnDay.first.date;

                          String formattedDate;
                          try {
                            formattedDate = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(firstJournalDate);
                          } catch (_) {
                            formattedDate = DateFormat('EEEE, dd MMM yyyy').format(firstJournalDate);
                          }

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6.0),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                            ),
                            color: surfaceColor,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => JournalScreen(selectedDate: firstJournalDate),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 18.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      formattedDate,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: textDark,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${journalsOnDay.length} Jurnal',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}