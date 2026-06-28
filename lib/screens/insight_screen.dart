import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_journal/screens/journal_notifier.dart';

import '../database/database_helper.dart';
import '../models/journal.dart';
import '../services/export_service.dart';
import '../services/statistics_service.dart';
import '../widgets/app_header.dart';

class InsightScreen extends StatefulWidget {
  const InsightScreen({super.key});

  @override
  State<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends State<InsightScreen> {
  List<Journal> _allJournals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Subscribe ke notifier global — refresh otomatis saat data berubah dari screen mana pun
    JournalNotifier.instance.addListener(_loadData);
    _loadData();
  }

  @override
  void dispose() {
    // Wajib unsubscribe agar tidak ada memory leak
    JournalNotifier.instance.removeListener(_loadData);
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final data = await DatabaseHelper.instance.getAllJournals();
      if (!mounted) return;
      setState(() {
        _allJournals = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint("Error loading insights: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final textDark = isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final textMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    final totalWords = StatisticsService.calculateTotalWords(_allJournals);
    final totalDays = StatisticsService.getTotalEntries(_allJournals);
    final moodPercentages = StatisticsService.calculateMoodPercentages(_allJournals);
    final topTags = StatisticsService.getTopTags(_allJournals);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            // Wajib agar RefreshIndicator bisa dipicu saat konten tidak overflow
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(
                  title: 'Insight',
                  subtitle: 'Pola kecil yang membantu.',
                ),
                const SizedBox(height: 8),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      // --- UTAMA: STATISTIK SEDERHANA CARD ---
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                        ),
                        color: colorScheme.surface,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Insight', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textDark)),
                              const SizedBox(height: 4),
                              Text('Statistik sederhana dari entri kamu.', style: TextStyle(color: textMuted, fontSize: 12)),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: textMuted.withValues(alpha: 0.12)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Kata', style: TextStyle(color: textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
                                          const SizedBox(height: 6),
                                          Text('$totalWords', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: textMuted.withValues(alpha: 0.12)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Hari ditulis', style: TextStyle(color: textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
                                          const SizedBox(height: 6),
                                          Text('$totalDays', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // --- DISTRIBUSI MOOD ---
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: textMuted.withValues(alpha: 0.12)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Distribusi mood', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textDark)),
                                    const SizedBox(height: 12),
                                    moodPercentages.isEmpty
                                        ? Text('Belum ada data distribusi mood.', style: TextStyle(color: textMuted, fontSize: 12))
                                        : ListView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: moodPercentages.length,
                                      itemBuilder: (context, index) {
                                        final key = moodPercentages.keys.elementAt(index);
                                        final value = moodPercentages[key]!;
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(key, style: TextStyle(fontSize: 12, color: textDark)),
                                                  Text('${(value * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, color: textDark, fontWeight: FontWeight.w500)),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(4),
                                                child: LinearProgressIndicator(
                                                  value: value,
                                                  minHeight: 6,
                                                  backgroundColor: textMuted.withValues(alpha: 0.1),
                                                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary.withValues(alpha: 0.7)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),

                              // --- TAG TERATAS ---
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: textMuted.withValues(alpha: 0.12)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Tag teratas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textDark)),
                                    const SizedBox(height: 12),
                                    topTags.isEmpty
                                        ? Text('Belum ada tag yang digunakan.', style: TextStyle(color: textMuted, fontSize: 12))
                                        : Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: topTags.map((entry) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: textMuted.withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: textMuted.withValues(alpha: 0.1)),
                                          ),
                                          child: Text(
                                            '${entry.key} (${entry.value})',
                                            style: TextStyle(fontSize: 12, color: textDark, fontWeight: FontWeight.w500),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // --- BAWAH: PRIVASI & TOMBOL EKSPOR IMPOR PURE TEXT ---
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                        ),
                        color: colorScheme.surface,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Simpan ke PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textDark)),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.picture_as_pdf, color: colorScheme.error),
                                        tooltip: 'Simpan ke PDF',
                                        onPressed: () async {
                                          final String? pdfPath = await ExportService.exportToPDF();

                                          if (!context.mounted) return;

                                          if (pdfPath == "KOSONG") {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('📭 Belum ada data jurnal untuk dicetak.')),
                                            );
                                          } else if (pdfPath != null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('📊 PDF Berhasil disimpan di:\n$pdfPath'),
                                                duration: const Duration(seconds: 3),
                                                backgroundColor: Colors.green,
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('❌ Gagal mengekstrak PDF.')),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: textMuted.withValues(alpha: 0.15)),
                        ),
                        color: colorScheme.surface,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Privasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: textDark)),
                                  Row(
                                    children: [
                                      // TOMBOL IMPOR
                                      OutlinedButton(
                                        onPressed: () {
                                          final TextEditingController jsonController = TextEditingController();
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Impor Jurnal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                              content: TextField(
                                                controller: jsonController,
                                                maxLines: 6,
                                                decoration: const InputDecoration(
                                                  hintText: 'Tempel (Paste) teks JSON cadanganmu di sini...',
                                                  border: OutlineInputBorder(),
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context),
                                                  child: const Text('Batal'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () async {
                                                    final success = await ExportService.importFromJSON(jsonController.text);
                                                    if (context.mounted) {
                                                      Navigator.pop(context);
                                                      if (success) {
                                                        // Notifikasi global — semua screen ikut refresh setelah impor
                                                        JournalNotifier.instance.notify();
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(content: Text('🎉 Impor jurnal berhasil dilakukan!')),
                                                        );
                                                      } else {
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          const SnackBar(content: Text('❌ Format JSON tidak sesuai.')),
                                                        );
                                                      }
                                                    }
                                                  },
                                                  child: const Text('Impor'),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          side: BorderSide(color: textMuted.withValues(alpha: 0.3)),
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        ),
                                        child: Text('Impor', style: TextStyle(color: textDark, fontSize: 13, fontWeight: FontWeight.w600)),
                                      ),
                                      const SizedBox(width: 8),

                                      // TOMBOL EKSPOR
                                      ElevatedButton(
                                        onPressed: () async {
                                          final String? jsonText = await ExportService.exportToJSONString();

                                          if (jsonText != null) {
                                            await Clipboard.setData(ClipboardData(text: jsonText));
                                          } else {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('❌ Gagal membuat teks cadangan.')),
                                              );
                                            }
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: colorScheme.primary,
                                          foregroundColor: isDark ? Colors.black : Colors.white,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          elevation: 0,
                                        ),
                                        child: const Text('Ekspor', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text('Semua data disimpan di perangkat ini saja.', style: TextStyle(color: textMuted, fontSize: 12)),
                              const SizedBox(height: 12),
                              Text(
                                'Ekspor akan menyalin data jurnal ke papan klip ponsel dan mencoba membuka WhatsApp secara otomatis. Impor dilakukan dengan menempelkan kembali teks tersebut.',
                                style: TextStyle(color: textMuted, fontSize: 12, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}