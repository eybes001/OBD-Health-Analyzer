import 'package:equatable/equatable.dart';
import 'package:logger/logger.dart';
import '../obd/obd_models.dart';

/// Health score risk levels
enum HealthRiskLevel {
  good,      // 85-100
  caution,   // 60-84
  highRisk,  // <60
}

/// Health analysis result
class HealthAnalysisResult extends Equatable {
  final int score; // 0-100
  final HealthRiskLevel riskLevel;
  final List<DiagnosticInsight> insights;
  final String recommendation;
  final DateTime analyzedAt;

  const HealthAnalysisResult({
    required this.score,
    required this.riskLevel,
    required this.insights,
    required this.recommendation,
    required this.analyzedAt,
  });

  @override
  List<Object?> get props => [score, riskLevel, insights, recommendation, analyzedAt];
}

/// Individual diagnostic insight
class DiagnosticInsight extends Equatable {
  final String title;
  final String description;
  final int severityScore; // How much this deducts from health score
  final String recommendation;

  const DiagnosticInsight({
    required this.title,
    required this.description,
    required this.severityScore,
    required this.recommendation,
  });

  @override
  List<Object?> get props => [title, description, severityScore, recommendation];
}

/// Health analysis engine - scores vehicle based on OBD-II data
class HealthAnalysisEngine {
  final Logger _logger = Logger();

  // Scoring rules constants
  static const int initialScore = 100;
  static const int storedDTCPenalty = 30;
  static const int pendingDTCPenalty = 15;
  static const int fuelTrimCaut10Penalty = 10;
  static const int fuelTrimCaut20Penalty = 25;
  static const int coolantAbnormalPenalty = 15;
  static const int misfirePenalty = 30;
  static const int o2SensorPenalty = 15;
  static const int monitorNotReadyPenalty = 20;

  /// Analyze complete OBD diagnostic data and return health score
  HealthAnalysisResult analyzeHealth(OBDDiagnosticData data) {
    int score = initialScore;
    final insights = <DiagnosticInsight>[];

    // Check stored DTCs
    if (data.storedDTCs.isNotEmpty) {
      score -= data.storedDTCs.length * storedDTCPenalty;
      insights.add(DiagnosticInsight(
        title: 'Stored Fault Codes',
        description: 'Found ${data.storedDTCs.length} stored diagnostic trouble code(s): ${data.storedDTCs.map((d) => d.code).join(', ')}',
        severityScore: data.storedDTCs.length * storedDTCPenalty,
        recommendation: 'Visit a mechanic to diagnose and repair the issue(s). Do not ignore stored DTCs.',
      ));
    }

    // Check pending DTCs
    if (data.pendingDTCs.isNotEmpty) {
      score -= data.pendingDTCs.length * pendingDTCPenalty;
      insights.add(DiagnosticInsight(
        title: 'Pending Fault Codes',
        description: 'Found ${data.pendingDTCs.length} pending diagnostic trouble code(s): ${data.pendingDTCs.map((d) => d.code).join(', ')}',
        severityScore: data.pendingDTCs.length * pendingDTCPenalty,
        recommendation: 'Pending codes may clear on their own. Monitor closely. If they persist, seek service.',
      ));
    }

    // Analyze fuel trims (STFT & LTFT)
    _analyzeFuelTrims(data.liveSensorData, score, insights);

    // Analyze coolant temperature
    _analyzeCoolantTemp(data.liveSensorData, score, insights);

    // Check for misfires (detected via DTC P0300-P0308)
    _analyzeMisfires(data.storedDTCs, score, insights);

    // Check O2 sensor status
    _analyzeO2Sensors(data.liveSensorData, score, insights);

    // Check readiness monitors
    _analyzeReadinessMonitors(data.readinessMonitors, score, insights);

    // Ensure score is within bounds
    score = score.clamp(0, 100);

    final riskLevel = _getRiskLevel(score);
    final recommendation = _getOverallRecommendation(score, insights);

    return HealthAnalysisResult(
      score: score,
      riskLevel: riskLevel,
      insights: insights,
      recommendation: recommendation,
      analyzedAt: DateTime.now(),
    );
  }

  /// Analyze fuel trim values
  void _analyzeFuelTrims(
    Map<String, double> sensorData,
    int currentScore,
    List<DiagnosticInsight> insights,
  ) {
    final stft = sensorData['Short Term Fuel Trim'] ?? 0.0;
    final ltft = sensorData['Long Term Fuel Trim'] ?? 0.0;

    // Check if outside ±10%
    if ((stft.abs() > 10 || ltft.abs() > 10) && (stft.abs() <= 20 && ltft.abs() <= 20)) {
      currentScore -= fuelTrimCaut10Penalty;
      insights.add(DiagnosticInsight(
        title: 'Fuel Trim Caution',
        description: 'Short term: ${stft.toStringAsFixed(1)}%, Long term: ${ltft.toStringAsFixed(1)}% - Slightly outside normal range',
        severityScore: fuelTrimCaut10Penalty,
        recommendation: 'Monitor fuel consumption. Check for vacuum leaks or fuel pressure issues.',
      ));
    }

    // Check if outside ±20%
    if (stft.abs() > 20 || ltft.abs() > 20) {
      currentScore -= fuelTrimCaut20Penalty;
      insights.add(DiagnosticInsight(
        title: 'Severe Fuel Trim Issue',
        description: 'Short term: ${stft.toStringAsFixed(1)}%, Long term: ${ltft.toStringAsFixed(1)}% - Significantly outside normal range',
        severityScore: fuelTrimCaut20Penalty,
        recommendation: 'This indicates a serious fuel system issue. Likely vacuum leak or fuel pressure problem. Service required.',
      ));
    }

    // Check for vacuum leak pattern: high LTFT + STFT
    if (ltft > 15 && stft > 10) {
      insights.add(DiagnosticInsight(
        title: 'Possible Vacuum Leak',
        description: 'High fuel trims (STFT: ${stft.toStringAsFixed(1)}%, LTFT: ${ltft.toStringAsFixed(1)}%) suggest vacuum leak',
        severityScore: 0, // Already penalized above
        recommendation: 'Check for vacuum hose leaks, loose fittings, or intake gasket issues.',
      ));
    }
  }

  /// Analyze coolant temperature
  void _analyzeCoolantTemp(
    Map<String, double> sensorData,
    int currentScore,
    List<DiagnosticInsight> insights,
  ) {
    final temp = sensorData['Coolant Temperature'] ?? 0.0;

    // Normal range: 80-100°C
    if (temp > 100) {
      currentScore -= coolantAbnormalPenalty;
      insights.add(DiagnosticInsight(
        title: 'High Coolant Temperature',
        description: 'Temperature: ${temp.toStringAsFixed(1)}°C - Higher than normal operating range',
        severityScore: coolantAbnormalPenalty,
        recommendation: 'Check coolant level, thermostat operation, and cooling fan function. Do not overload the vehicle.',
      ));
    } else if (temp < 50 && temp > 0) {
      insights.add(DiagnosticInsight(
        title: 'Low Coolant Temperature',
        description: 'Temperature: ${temp.toStringAsFixed(1)}°C - Vehicle may not be fully warmed up',
        severityScore: 0, // No penalty for cold start
        recommendation: 'Warm up the vehicle before heavy use. Check thermostat if temp does not increase.',
      ));
    }
  }

  /// Check for misfire trouble codes
  void _analyzeMisfires(
    List<DTC> dtcs,
    int currentScore,
    List<DiagnosticInsight> insights,
  ) {
    final misfireCodes = dtcs.where((d) => d.code.startsWith('P030')).toList();
    
    if (misfireCodes.isNotEmpty) {
      currentScore -= misfirePenalty;
      insights.add(DiagnosticInsight(
        title: 'Engine Misfires Detected',
        description: 'Found ${misfireCodes.length} misfire code(s)',
        severityScore: misfirePenalty,
        recommendation: 'Replace spark plugs, check ignition coils, fuel injectors, and compression. Critical for engine health.',
      ));
    }
  }

  /// Analyze O2 sensor readings
  void _analyzeO2Sensors(
    Map<String, double> sensorData,
    int currentScore,
    List<DiagnosticInsight> insights,
  ) {
    final o2_1 = sensorData['O2 Sensor 1 (Bank 1)'] ?? 0.0;
    final o2_2 = sensorData['O2 Sensor 2 (Bank 1)'] ?? 0.0;

    // O2 sensors should be active (switching between 0.0-0.8V)
    // If voltage is static or out of range, sensor may be faulty
    if ((o2_1 < 0.1 && o2_1 >= 0) || o2_1 > 0.9) {
      currentScore -= o2SensorPenalty;
      insights.add(DiagnosticInsight(
        title: 'O2 Sensor Issue',
        description: 'Sensor 1 voltage: ${o2_1.toStringAsFixed(2)}V - Not switching properly',
        severityScore: o2SensorPenalty,
        recommendation: 'O2 sensor may be faulty or wiring issue. Replace if necessary.',
      ));
    }
  }

  /// Analyze OBD-II readiness monitors
  void _analyzeReadinessMonitors(
    List<ReadinessMonitor> monitors,
    int currentScore,
    List<DiagnosticInsight> insights,
  ) {
    final notReadyCount = monitors.where((m) => !m.isReady).length;

    if (notReadyCount > 0 && notReadyCount < monitors.length) {
      currentScore -= monitorNotReadyPenalty;
      insights.add(DiagnosticInsight(
        title: 'Readiness Monitors Not Complete',
        description: '${notReadyCount}/${monitors.length} monitors not ready: ${monitors.where((m) => !m.isReady).map((m) => m.name).join(', ')}',
        severityScore: monitorNotReadyPenalty,
        recommendation: 'Perform driving cycle to complete monitors. This is normal after codes are cleared.',
      ));
    }

    // Check for suspicious reset pattern
    if (notReadyCount == monitors.length) {
      insights.add(DiagnosticInsight(
        title: 'Recent System Reset',
        description: 'All readiness monitors are not ready - codes may have been recently cleared',
        severityScore: 0,
        recommendation: 'Complete a full driving cycle (highway + city) to set all monitors.',
      ));
    }
  }

  /// Determine risk level based on score
  HealthRiskLevel _getRiskLevel(int score) {
    if (score >= 85) return HealthRiskLevel.good;
    if (score >= 60) return HealthRiskLevel.caution;
    return HealthRiskLevel.highRisk;
  }

  /// Get overall recommendation text
  String _getOverallRecommendation(int score, List<DiagnosticInsight> insights) {
    if (score >= 85) {
      return 'Your vehicle is in good health. Continue regular maintenance.';
    } else if (score >= 60) {
      return 'Your vehicle has minor issues that should be addressed soon. Caution advised.';
    } else {
      return 'URGENT: Your vehicle has serious issues. Do not delay maintenance. Visit a service center immediately.';
    }
  }

  /// Calculate rolling average for smoothing sensor values
  double calculateRollingAverage(List<double> values, {int window = 5}) {
    if (values.isEmpty) return 0.0;
    final recentValues = values.length > window
        ? values.sublist(values.length - window)
        : values;
    return recentValues.reduce((a, b) => a + b) / recentValues.length;
  }

  /// Normalize sensor value to 0-1 range for comparison
  double normalizeSensorValue(double value, double min, double max) {
    if (max <= min) return 0.0;
    return ((value - min) / (max - min)).clamp(0.0, 1.0);
  }
}
