import 'package:flutter/material.dart';

/// Singleton ChangeNotifier yang menjadi "bus" global untuk semua perubahan data jurnal.
/// Setiap screen yang perlu ikut serta cukup addListener ke sini.
/// Setiap operasi tulis (tambah / edit / hapus) cukup panggil JournalNotifier.instance.notify().
class JournalNotifier extends ChangeNotifier {
  JournalNotifier._internal();
  static final JournalNotifier instance = JournalNotifier._internal();

  /// Panggil ini setiap kali data jurnal berubah (tambah, edit, hapus).
  void notify() => notifyListeners();
}