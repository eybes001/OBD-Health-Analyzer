import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/analysis/health_analysis_engine.dart';
import '../../core/providers.dart';

class ResultsScreen extends ConsumerWidget {
  const ResultsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisResult = ref.watch(healthAnalysisResultProvider);
    final diagnosticData = ref.watch(obdDiagnosticDataProvider);
    final connectedDevice = ref.watch(connectedDeviceProvider);

    if (analysisResult == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Results')),
        body: const Center(child: Text('No analysis data available')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Health Report'),
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              ref.read(healthAnalysisResultProvider.notifier).clear();
              ref.read(obdDiagnosticDataProvider.notifier).clear();
              Navigator.of(context).pushNamedAndRemoveUntil('/scan', (_) => false);
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Score Card
          SliverToBoxAdapter(
            child: _HealthScoreCard(
              score: analysisResult.score,
              riskLevel: analysisResult.riskLevel,
              scannedAt: analysisResult.analyzedAt,
              deviceName: connectedDevice?.name ?? 'Unknown',
            ),
          ),

          // Recommendation
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                color: _getRecommendationColor(analysisResult.riskLevel).withOpacity(0.15),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommendation',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: _getRecommendationColor(analysisResult.riskLevel),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        analysisResult.recommendation,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Diagnostic Issues
          if (analysisResult.insights.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Diagnostic Issues',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final insight = analysisResult.insights[index];
                  return _InsightCard(insight: insight);
                },
                childCount: analysisResult.insights.length,
              ),
            ),
          ),

          // Live Data Section
          if (diagnosticData != null && diagnosticData.liveSensorData.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Live Sensor Data',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),

          if (diagnosticData != null)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entries = diagnosticData.liveSensorData.entries.toList();
                    final entry = entries[index];
                    return _SensorDataCard(
                      label: entry.key,
                      value: entry.value,
                    );
                  },
                  childCount: diagnosticData.liveSensorData.length,
                ),
              ),
            ),

          // DTC Section
          if (diagnosticData != null &&
              (diagnosticData.storedDTCs.isNotEmpty ||
                  diagnosticData.pendingDTCs.isNotEmpty))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Trouble Codes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),

          if (diagnosticData != null && diagnosticData.storedDTCs.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final dtc = diagnosticData.storedDTCs[index];
                    return _DTCCard(dtc: dtc, isPending: false);
                  },
                  childCount: diagnosticData.storedDTCs.length,
                ),
              ),
            ),

          if (diagnosticData != null && diagnosticData.pendingDTCs.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final dtc = diagnosticData.pendingDTCs[index];
                    return _DTCCard(dtc: dtc, isPending: true);
                  },
                  childCount: diagnosticData.pendingDTCs.length,
                ),
              ),
            ),

          // Readiness Monitors
          if (diagnosticData != null && diagnosticData.readinessMonitors.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text(
                  'Readiness Monitors',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),

          if (diagnosticData != null)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final monitor = diagnosticData.readinessMonitors[index];
                    return _MonitorTile(monitor: monitor);
                  },
                  childCount: diagnosticData.readinessMonitors.length,
                ),
              ),
            ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(healthAnalysisResultProvider.notifier).clear();
          ref.read(obdDiagnosticDataProvider.notifier).clear();
          Navigator.of(context).pushNamedAndRemoveUntil('/scan', (_) => false);
        },
        label: const Text('New Scan'),
        icon: const Icon(Icons.refresh),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  Color _getRecommendationColor(HealthRiskLevel level) {
    switch (level) {
      case HealthRiskLevel.good:
        return Colors.green;
      case HealthRiskLevel.caution:
        return Colors.amber;
      case HealthRiskLevel.highRisk:
        return Colors.red;
    }
  }
}

class _HealthScoreCard extends StatelessWidget {
  final int score;
  final HealthRiskLevel riskLevel;
  final DateTime scannedAt;
  final String deviceName;

  const _HealthScoreCard({
    required this.score,
    required this.riskLevel,
    required this.scannedAt,
    required this.deviceName,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getScoreColor(score);

    return Container(
      color: Colors.blueAccent,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Score',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: white,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withOpacity(0.3), color],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$score',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '/ 100',
                        style: TextStyle(color: color),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        riskLevel.toString().split('.').last.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Device: $deviceName',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Scanned: ${scannedAt.hour}:${scannedAt.minute.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 85) return Colors.green;
    if (score >= 60) return Colors.amber;
    return Colors.red;
  }
}

class _InsightCard extends StatelessWidget {
  final DiagnosticInsight insight;

  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amber,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insight.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '−${insight.severityScore}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              insight.description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, size: 16, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight.recommendation,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SensorDataCard extends StatelessWidget {
  final String label;
  final double value;

  const _SensorDataCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value.toStringAsFixed(1),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.blueAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DTCCard extends StatelessWidget {
  final DTC dtc;
  final bool isPending;

  const _DTCCard({required this.dtc, required this.isPending});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isPending ? Colors.amber.shade50 : Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              isPending ? Icons.schedule : Icons.error,
              color: isPending ? Colors.amber : Colors.red,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dtc.code,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dtc.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isPending ? Colors.amber : Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isPending ? 'Pending' : 'Active',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonitorTile extends StatelessWidget {
  final ReadinessMonitor monitor;

  const _MonitorTile({required this.monitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          monitor.isReady ? Icons.check_circle : Icons.pending_actions,
          color: monitor.isReady ? Colors.green : Colors.amber,
        ),
        title: Text(monitor.name),
        trailing: Text(
          monitor.isReady ? 'Ready' : 'Not Ready',
          style: TextStyle(
            color: monitor.isReady ? Colors.green : Colors.amber,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class DTC {
  final String code;
  final String description;

  const DTC({
    required this.code,
    required this.description,
  });
}

class ReadinessMonitor {
  final String name;
  final bool isReady;

  const ReadinessMonitor({
    required this.name,
    required this.isReady,
  });
}

const white = Colors.white;
