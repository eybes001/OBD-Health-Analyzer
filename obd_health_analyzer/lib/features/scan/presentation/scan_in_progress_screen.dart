import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../data/scan_controller.dart';

class ScanInProgressScreen extends ConsumerStatefulWidget {
  const ScanInProgressScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ScanInProgressScreen> createState() =>
      _ScanInProgressScreenState();
}

class _ScanInProgressScreenState extends ConsumerState<ScanInProgressScreen> {
  @override
  void initState() {
    super.initState();
    // Start OBD scan when screen loads
    Future.microtask(() {
      ref.read(scanControllerProvider).performOBDScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(scanProgressProvider);
    final scanError = ref.watch(scanErrorProvider);
    final analysisResult = ref.watch(healthAnalysisResultProvider);

    // Navigate to results when scan is complete
    if (analysisResult != null && scanError == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/results');
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanning Vehicle'),
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              color: Colors.blueAccent,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Analyzing Vehicle',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please keep the adapter connected',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Progress indicator
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: CircularProgressIndicator(
                          value: progress / 100,
                          strokeWidth: 8,
                          valueColor: AlwaysStoppedAnimation(
                            _getProgressColor(progress),
                          ),
                          backgroundColor: Colors.grey.shade200,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$progress%',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getProgressLabel(progress),
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Scan steps
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScanStepTile(
                    title: 'Connecting Device',
                    isCompleted: progress > 5,
                    isActive: progress <= 5,
                  ),
                  _ScanStepTile(
                    title: 'Reading Stored Codes',
                    isCompleted: progress > 20,
                    isActive: progress > 5 && progress <= 20,
                  ),
                  _ScanStepTile(
                    title: 'Checking Pending Codes',
                    isCompleted: progress > 30,
                    isActive: progress > 20 && progress <= 30,
                  ),
                  _ScanStepTile(
                    title: 'Reading Live Data',
                    isCompleted: progress > 70,
                    isActive: progress > 30 && progress <= 70,
                  ),
                  _ScanStepTile(
                    title: 'Analyzing Results',
                    isCompleted: progress >= 100,
                    isActive: progress > 70 && progress < 100,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Error message
            if (scanError != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade700,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Scan Failed',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.red.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          scanError,
                          style: TextStyle(color: Colors.red.shade700),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getProgressLabel(int progress) {
    if (progress < 10) return 'Initializing...';
    if (progress < 25) return 'Reading Codes...';
    if (progress < 40) return 'Checking Status...';
    if (progress < 75) return 'Reading Sensors...';
    if (progress < 95) return 'Analyzing Data...';
    return 'Complete!';
  }

  Color _getProgressColor(int progress) {
    if (progress < 50) return Colors.blueAccent;
    if (progress < 75) return Colors.amber;
    return Colors.green;
  }
}

class _ScanStepTile extends StatelessWidget {
  final String title;
  final bool isCompleted;
  final bool isActive;

  const _ScanStepTile({
    required this.title,
    required this.isCompleted,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? Colors.green
                  : isActive
                  ? Colors.blueAccent
                  : Colors.grey.shade300,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white)
                  : isActive
                  ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                  const AlwaysStoppedAnimation(Colors.white),
                ),
              )
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isActive ? Colors.blueAccent : Colors.grey.shade600,
                fontWeight:
                isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
