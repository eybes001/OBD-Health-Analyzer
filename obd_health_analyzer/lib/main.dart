import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/scan/presentation/scan_screen.dart';
import 'features/scan/presentation/scan_in_progress_screen.dart';
import 'features/results/presentation/results_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: OBDHealthAnalyzerApp(),
    ),
  );
}

class OBDHealthAnalyzerApp extends StatelessWidget {
  const OBDHealthAnalyzerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OBD Health Analyzer',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.blueAccent,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        cardTheme: CardTheme(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
      home: const ScanScreen(),
      routes: {
        '/scan': (context) => const ScanScreen(),
        '/scan-in-progress': (context) => const ScanInProgressScreen(),
        '/results': (context) => const ResultsScreen(),
      },
    );
  }
}
