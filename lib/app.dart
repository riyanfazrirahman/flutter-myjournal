import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/monthly_screen.dart';
import 'screens/insight_screen.dart';
import 'widgets/bottom_nav.dart';

class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const JournalScreen(),
    const MonthlyScreen(),
    const InsightScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- PERBAIKAN: Hapus atau set null AppBar bawaan di sini ---
      appBar: null,

      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}