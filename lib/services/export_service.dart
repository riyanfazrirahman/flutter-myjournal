import 'dart:convert';
import 'dart:io'; // <--- WAJIB: Untuk membaca objek 'File'
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart'; // <--- WAJIB: Untuk 'getApplicationDocumentsDirectory'
import 'package:pdf/pdf.dart'; // <--- WAJIB: Untuk 'PdfPageFormat' dan 'PdfColors'
import 'package:pdf/widgets.dart' as pw;

import '../database/database_helper.dart';
import '../models/journal.dart';

class ExportService {
  // 1. Ambil data dari database dan ubah menjadi Teks String JSON mentah
  static Future<String?> exportToJSONString() async {
    try {
      final db = DatabaseHelper.instance;
      final List<Journal> journals = await db.getAllJournals();

      final List<Map<String, dynamic>> mapList = journals
          .map((j) => j.toMap())
          .toList();

      return jsonEncode(mapList);
    } catch (e) {
      debugPrint("Gagal Ekspor Data Ke Teks: $e");
      return null;
    }
  }

  // 2. Fungsi impor dari teks string JSON langsung dimasukkan kembali ke Database
  static Future<bool> importFromJSON(String jsonRawText) async {
    try {
      if (jsonRawText.isEmpty) return false;

      final List<dynamic> decodedData = jsonDecode(jsonRawText);
      final db = DatabaseHelper.instance;

      for (var item in decodedData) {
        if (item is Map<String, dynamic>) {
          final journal = Journal.fromMap(item);
          await db.insertJournal(journal);
        }
      }
      return true;
    } catch (e) {
      debugPrint("Gagal Impor Data dari Teks: $e");
      return false;
    }
  }

  // 3. FUNGSI CETAK JURNAL KE PDF
  static Future<String?> exportToPDF() async {
    try {
      final db = DatabaseHelper.instance;
      final List<Journal> journals = await db.getAllJournals();

      if (journals.isEmpty) return "KOSONG";

      // Inisialisasi Dokumen PDF
      final pdf = pw.Document();

      // Desain Layout dan Tambahkan Konten Jurnal
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              // Header Utama File PDF
              pw.Center(
                child: pw.Text(
                  'ARSIP JURNAL SAYA',
                  style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
                ),
              ),
              pw.Center(
                child: pw.Text(
                  'Dicetak pada: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
              ),
              pw.SizedBox(height: 24),

              // Looping untuk menyusun template Jurnal
              pw.ListView.builder(
                itemCount: journals.length,
                itemBuilder: (context, index) {
                  final j = journals[index];

                  return pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 20),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start, // <--- PERBAIKAN: Sebelumnya typo 'cross pw.CrossAxisAlignment'
                      children: [
                        // Pembuka Garis
                        pw.Text('----------------------------------------------------------------------------------------------------',
                            style: const pw.TextStyle(color: PdfColors.grey500)),
                        pw.SizedBox(height: 4),

                        // Hari, Tanggal
                        pw.Text('Tanggal: ${j.date}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11, color: PdfColors.blueGrey800)),
                        pw.SizedBox(height: 4),

                        // Judul Jurnal
                        pw.Text('Judul: ${j.title}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                        pw.SizedBox(height: 6),

                        // Catatan Jurnal
                        pw.Text(j.content, style: const pw.TextStyle(fontSize: 12), textAlign: pw.TextAlign.justify),
                        pw.SizedBox(height: 6),

                        // Tag dan Mood
                        pw.Row(
                          children: [
                            pw.Text('[Tag: ${j.tags ?? "-"}]   ', style: const pw.TextStyle(fontSize: 10, color: PdfColors.blue700)),
                            pw.Text('[Mood: ${j.moodLabel ?? "-"}]', style: const pw.TextStyle(fontSize: 10, color: PdfColors.orange700)),
                          ],
                        ),
                        pw.SizedBox(height: 4),

                        // Penutup Garis
                        pw.Text('----------------------------------------------------------------------------------------------------',
                            style: const pw.TextStyle(color: PdfColors.grey500)),
                      ],
                    ),
                  );
                },
              ),
            ];
          },
        ),
      );

      // Simpan File PDF Fisik ke Dokumen HP
      // --- PERBAIKAN: Menggunakan getExternalStorageDirectory untuk Android ---
      String? path;
      if (Platform.isAndroid) {
        final directory = await getExternalStorageDirectory();
        // Path ini biasanya mengarah ke Android/data/nama_package/files
        // Kamu juga bisa mencoba mendapatkan direktori unduhan utama jika diizinkan
        path = directory?.path;
      } else {
        final directory = await getApplicationDocumentsDirectory();
        path = directory.path;
      }

      if (path == null) return null;

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final File file = File('$path/Jurnal_Backup_$timestamp.pdf');

      await file.writeAsBytes(await pdf.save());
      return file.path;

    } catch (e) {
      debugPrint("Gagal membuat PDF: $e");
      return null;
    }
  }
}