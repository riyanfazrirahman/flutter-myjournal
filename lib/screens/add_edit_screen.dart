import 'package:flutter/material.dart';
import 'package:my_journal/services/statistics_service.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/journal.dart';
import '../models/mood.dart';
import '../widgets/app_header.dart';

class AddEditScreen extends StatefulWidget {
  final Journal? journal;

  const AddEditScreen({super.key, this.journal});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();

  String _selectedMood = 'Biasa Saja';
  DateTime _selectedDate = DateTime.now();

  List<Journal> _allJournals = [];

  // Tag suggestion state
  List<String> _suggestedTags = [];   // top tag dari riwayat
  List<String> _addedTags = [];       // tag yang sudah masuk ke input

  @override
  void initState() {
    super.initState();
    _loadAllJournals();

    final moods = Mood.defaultMoods;
    if (!moods.any((m) => m.label == _selectedMood) && moods.isNotEmpty) {
      _selectedMood = moods.first.label;
    }

    if (widget.journal != null) {
      _titleController.text = widget.journal!.title;
      _contentController.text = widget.journal!.content;
      _selectedMood = widget.journal!.moodLabel;
      _selectedDate = widget.journal!.date;
      _tagsController.text = widget.journal!.tags.join(', ');
      // Tag yang sudah ada dianggap sudah ditambahkan → sembunyikan dari saran
      _addedTags = List<String>.from(widget.journal!.tags);
    }
  }

  Future<void> _loadAllJournals() async {
    final data = await DatabaseHelper.instance.getAllJournals();
    if (!mounted) return;
    final topTags = StatisticsService.getTopTags(data); // List<MapEntry<String, int>>
    setState(() {
      _allJournals = data;
      _suggestedTags = topTags
          .map((e) => e.key)
          .where((tag) => !_addedTags.contains(tag))
          .take(3)
          .toList();
    });
  }

  /// Dipanggil saat user tap chip saran — tambahkan tag ke input field
  void _addSuggestedTag(String tag) {
    final current = _tagsController.text.trim();
    if (current.isEmpty) {
      _tagsController.text = tag;
    } else {
      // Cek apakah tag sudah ada di input (ketik manual)
      final existingTags = current
          .split(',')
          .map((t) => t.trim().toLowerCase())
          .toList();
      if (existingTags.contains(tag.toLowerCase())) return;
      _tagsController.text = '$current, $tag';
    }
    // Pindah kursor ke akhir
    _tagsController.selection = TextSelection.fromPosition(
      TextPosition(offset: _tagsController.text.length),
    );

    setState(() {
      _addedTags.add(tag);
      _suggestedTags.remove(tag);
    });
  }

  Future<void> _saveJournal() async {
    if (!_formKey.currentState!.validate()) return;

    final List<String> tags = _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    final journal = Journal(
      id: widget.journal?.id,
      title: _titleController.text,
      content: _contentController.text,
      moodLabel: _selectedMood,
      date: _selectedDate,
      tags: tags,
    );

    if (widget.journal == null) {
      await DatabaseHelper.instance.insertJournal(journal);
    } else {
      await DatabaseHelper.instance.updateJournal(journal);
    }

    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _deleteJournal() async {
    if (widget.journal?.id != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus Jurnal?'),
          content: const Text('Cerita ini akan dihapus secara permanen.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await DatabaseHelper.instance.deleteJournal(widget.journal!.id!);
        if (mounted) Navigator.pop(context, true);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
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
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: widget.journal == null ? 'Tulis jurnal' : 'Edit jurnal',
              subtitle: 'Tulis cepat, simpan otomatis.',
              isEditPage: true,
            ),
            const SizedBox(height: 8),

            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.journal == null ? 'Jurnal baru' : 'Ubah jurnal',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textDark),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  border: Border.all(color: textMuted.withOpacity(0.2)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('Hari ini', style: TextStyle(fontSize: 12, color: textDark, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pilih tanggal, lalu tulis atau edit entri.',
                            style: TextStyle(fontSize: 14, color: textMuted),
                          ),
                          const SizedBox(height: 20),

                          // ── TANGGAL ──────────────────────────────────────────
                          Text('Tanggal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textDark)),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: _pickDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                border: Border.all(color: textMuted.withOpacity(0.2)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('MM/dd/yyyy').format(_selectedDate),
                                    style: TextStyle(color: textDark),
                                  ),
                                  Icon(Icons.calendar_today_outlined, size: 18, color: textMuted),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ── MOOD ─────────────────────────────────────────────
                          Text('Mood', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textDark)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedMood,
                            dropdownColor: colorScheme.surface,
                            isExpanded: true,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: textMuted.withOpacity(0.2)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: colorScheme.primary),
                              ),
                            ),
                            items: Mood.defaultMoods.map((Mood mood) {
                              return DropdownMenuItem<String>(
                                value: mood.label,
                                child: Row(
                                  children: [
                                    Text(mood.emoji, style: const TextStyle(fontSize: 20)),
                                    const SizedBox(width: 12),
                                    Text(mood.label, style: TextStyle(color: textDark, fontSize: 15)),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedMood = val!),
                          ),
                          const SizedBox(height: 20),

                          // ── JUDUL ────────────────────────────────────────────
                          Text('Judul', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textDark)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _titleController,
                            style: TextStyle(color: textDark),
                            decoration: _buildInputDecoration('Contoh: Hari yang produktif', textMuted, colorScheme.primary),
                            validator: (val) => val!.isEmpty ? 'Judul tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 20),

                          // ── TAG + SUGGESTION ─────────────────────────────────
                          Text('Tag (pisahkan dengan koma)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textDark)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _tagsController,
                            style: TextStyle(color: textDark),
                            decoration: _buildInputDecoration('kerja, keluarga, olahraga', textMuted, colorScheme.primary),
                          ),

                          // Chip saran tag — hanya tampil jika masih ada saran
                          if (_suggestedTags.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _suggestedTags.map((tag) {
                                return GestureDetector(
                                  onTap: () => _addSuggestedTag(tag),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: colorScheme.primary.withOpacity(0.25),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.add,
                                          size: 13,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '#$tag',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                          const SizedBox(height: 20),

                          // ── CATATAN ──────────────────────────────────────────
                          Text('Catatan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textDark)),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _contentController,
                            maxLines: 6,
                            style: TextStyle(color: textDark),
                            decoration: _buildInputDecoration('Tulis apa pun. Tidak ada format yang salah.', textMuted, colorScheme.primary),
                            validator: (val) => val!.isEmpty ? 'Isi cerita tidak boleh kosong' : null,
                          ),
                          const SizedBox(height: 24),

                          // ── TOMBOL SIMPAN / HAPUS ────────────────────────────
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: _saveJournal,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: colorScheme.primary,
                                      foregroundColor: isDark ? Colors.black : Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      elevation: 0,
                                    ),
                                    child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                  if (widget.journal != null) ...[
                                    const SizedBox(width: 12),
                                    OutlinedButton(
                                      onPressed: _deleteJournal,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side: const BorderSide(color: Color(0xFFFFE4E6)),
                                        backgroundColor: const Color(0xFFFFF1F2),
                                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Tersimpan di perangkat (localStorage).',
                                style: TextStyle(fontSize: 12, color: textMuted, height: 1.2),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, Color textMuted, Color primary) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: textMuted.withOpacity(0.6), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: textMuted.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}