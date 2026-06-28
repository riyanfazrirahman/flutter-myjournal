import 'package:flutter/material.dart';
import 'package:my_journal/screens/add_edit_screen.dart';
import 'package:my_journal/screens/journal_notifier.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/journal.dart';
import '../models/mood.dart';
import '../widgets/app_header.dart';

class JournalScreen extends StatefulWidget {
  final DateTime? selectedDate;

  const JournalScreen({super.key, this.selectedDate});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  List<Journal> _journals = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  late DateTime _targetDate;

  @override
  void initState() {
    super.initState();
    _targetDate = widget.selectedDate ?? DateTime.now();
    // Subscribe ke notifier global — refresh otomatis saat data berubah dari screen mana pun
    JournalNotifier.instance.addListener(_fetchJournals);
    _fetchJournals();
  }

  @override
  void dispose() {
    // Wajib unsubscribe agar tidak ada memory leak
    JournalNotifier.instance.removeListener(_fetchJournals);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchJournals() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final data = await DatabaseHelper.instance.getAllJournals();

      final filteredData = data.where((journal) {
        return journal.date.year == _targetDate.year &&
            journal.date.month == _targetDate.month &&
            journal.date.day == _targetDate.day;
      }).toList();

      if (!mounted) return;
      setState(() {
        _journals = filteredData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint("Error fetching journals: $e");
    }
  }

  Future<void> _searchJournals(String query) async {
    if (query.isEmpty) {
      _fetchJournals();
      return;
    }
    if (!mounted) return;
    setState(() => _isLoading = true);

    final data = await DatabaseHelper.instance.searchJournals(query);

    final filteredSearch = data.where((journal) {
      return journal.date.year == _targetDate.year &&
          journal.date.month == _targetDate.month &&
          journal.date.day == _targetDate.day;
    }).toList();

    if (!mounted) return;
    setState(() {
      _journals = filteredSearch;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final textDark = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final isToday = DateFormat('yyyy-MM-dd').format(_targetDate) == DateFormat('yyyy-MM-dd').format(DateTime.now());

    final headerTitle = widget.selectedDate != null ? 'Riwayat' : 'Jurnal Harian';
    final headerSubtitle = isToday
        ? 'Hari Ini'
        : DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(_targetDate);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: widget.selectedDate != null
          ? AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      )
          : null,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeader(
              title: headerTitle,
              subtitle: headerSubtitle,
            ),

            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 20.0, right: 20.0, bottom: 8.0),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: textDark),
                decoration: InputDecoration(
                  hintText: 'Cari jurnal pada hari ini...',
                  hintStyle: TextStyle(color: textMuted.withValues(alpha: 0.6), fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  filled: true,
                  fillColor: colorScheme.surface,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colorScheme.primary),
                  ),
                ),
                onChanged: _searchJournals,
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                onRefresh: _fetchJournals,
                child: _journals.isEmpty
                    ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                    Center(
                      child: Text(
                        'Tidak ada jurnal pada tanggal ini.',
                        style: TextStyle(color: textMuted),
                      ),
                    ),
                  ],
                )
                    : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  itemCount: _journals.length,
                  itemBuilder: (context, index) {
                    final journal = _journals[index];

                    final matchingMood = Mood.defaultMoods.firstWhere(
                          (m) => m.label.toLowerCase() == journal.moodLabel.toLowerCase(),
                      orElse: () => Mood(label: 'Biasa Saja', emoji: '😐', color: Colors.grey),
                    );

                    String formattedDate;
                    try {
                      formattedDate = DateFormat('EEE, dd MMM', 'id_ID').format(journal.date);
                    } catch (_) {
                      formattedDate = DateFormat('EEE, dd MMM').format(journal.date);
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                      ),
                      color: colorScheme.surface,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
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
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        formattedDate,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      journal.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '"${journal.content}"',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: textMuted,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    if (journal.tags.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: journal.tags.map((tag) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: textMuted.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '#$tag',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                color: textMuted,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: matchingMood.color.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  matchingMood.emoji,
                                  style: const TextStyle(fontSize: 22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}