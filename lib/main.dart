import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // <-- 1. Import ini
import 'app.dart';
import 'theme/theme.dart';

void main() async {
  // Memastikan framework Flutter siap sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Journal App',
      debugShowCheckedModeBanner: false,

      // Menggunakan konfigurasi tema dari lib/theme/theme.dart
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Otomatis mengikuti pengaturan sistem HP
      // Halaman pertama yang dibuka
      home: const AppLayout(),
    );
  }
}
