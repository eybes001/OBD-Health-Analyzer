# Health Analysis Algorithm Documentation

## Overview

The health analysis engine scores a vehicle's health based on OBD-II diagnostic data, producing:
- **Health Score**: 0-100 point scale
- **Risk Level**: GOOD / CAUTION / HIGH RISK
- **Diagnostic Insights**: Specific issues and recommendations

## Scoring System

### Base Score
```
Initial Score = 100 points
```

### Penalty Rules

| Issue | Penalty | Severity |
|-------|---------|----------|
| Each Stored DTC | −30 | Critical |
| Each Pending DTC | −15 | Warning |
| Fuel trim ±10-20% | −10 | Caution |
| Fuel trim >±20% | −25 | Critical |
| High coolant temp (>100°C) | −15 | Warning |
| Misfires (P030x codes) | −30 | Critical |
| O2 sensor not switching | −15 | Warning |
| Readiness monitors not ready | −20 | Warning |

### Example Calculations

#### Example 1: Good Vehicle
```
Base Score:           100
No DTCs:              0
No fuel trim issues:  0
Coolant 85°C:         0
O2 sensors normal:    0
All monitors ready:   0
─────────────────────────
Final Score:          100 ✓ GOOD
```

#### Example 2: Warning Indicators
```
Base Score:              100
1 stored DTC (P0101):   −30
Fuel trim 12%:          −10
1 monitor not ready:    −20
─────────────────────────
Final Score:             40 ✗ HIGH RISK
```

#### Example 3: Minor Issues
```
Base Score:                100
0 stored DTCs:              0
0 pending DTCs:             0
Fuel trim 8%:               0
1 pending DTC (P0200):     −15
─────────────────────────
Final Score:                85 ✓ GOOD
(Note: 85 is borderline)
```

## Risk Levels

### GOOD (Score 85-100)
**Recommendation**: Continue regular maintenance
- No critical issues
- All readiness monitors ready
- Fuel trims within normal range
- Engine temperature normal
- No detected misfires

**Actions**:
- Follow manufacturer maintenance schedule
- Regular oil changes, air filter replacement
- Annual emissions test

### CAUTION (Score 60-84)
**Recommendation**: Schedule service soon
- Minor issues present
- Some readiness monitors incomplete
- Moderate fuel trim variations
- Temperature slightly elevated

**Actions**:
- Book diagnostic appointment
- Don't ignore warning lights
- Avoid heavy acceleration/loads
- May fail emissions test

### HIGH RISK (Score <60)
**Recommendation**: URGENT - Seek immediate service
- Critical issues detected
- Multiple DTCs present
- Severe fuel trim problems
- Engine temperature dangerously high
- Potential misfire condition

**Actions**:
- Visit repair shop immediately
- Do not drive if possible
- Turn off heavy electrical loads
- Will definitely fail emissions test

## Diagnostic Insights Engine

The analysis engine generates specific, actionable insights for common issues:

### 1. Stored/Pending Trouble Codes

**Detection**:
```
IF stored_DTCs.count > 0 THEN
  Issue: "Stored Fault Codes"
  Penalty: 30 × count
  Severity: CRITICAL
```

**Recommendation**:
- "Visit a mechanic to diagnose and repair"
- Show actual DTC codes
- Link to DTC database

**Example Output**:
```
Issue: Stored Fault Codes
Found 1 stored diagnostic trouble code(s): P0101
Penalty: −30 points
Recommendation: Visit a mechanic to diagnose and repair the issue(s).
```

### 2. Fuel Trim Analysis

**Detection - Moderate Trim**:
```
IF (ABS(STFT) > 10 OR ABS(LTFT) > 10) AND 
   (ABS(STFT) <= 20 AND ABS(LTFT) <= 20) THEN
  Issue: "Fuel Trim Caution"
  Penalty: −10
```

**Detection - Severe Trim**:
```
IF ABS(STFT) > 20 OR ABS(LTFT) > 20 THEN
  Issue: "Severe Fuel Trim Issue"
  Penalty: −25
```

**Special Pattern - Vacuum Leak**:
```
IF LTFT > 15 AND STFT > 10 THEN
  Issue: "Possible Vacuum Leak"
  Description: "High fuel trims suggest air entering intake"
  Recommendation: "Check vacuum hoses, intake gaskets"
```

**Example Output**:
```
Issue: Fuel Trim Caution
STFT: 12.5%, LTFT: 8.3%
Penalty: −10 points
Recommendation: Fuel consumption may increase. Check for vacuum leaks.
```

### 3. Coolant Temperature Analysis

**Detection - High**:
```
IF coolant_temp > 100 THEN
  Issue: "High Coolant Temperature"
  Penalty: −15
```

**Detection - Low (Cold Start)**:
```
IF coolant_temp < 50 AND coolant_temp > 0 THEN
  Issue: "Low Coolant Temperature"
  Penalty: 0 (informational)
```

**Example Output**:
```
Issue: High Coolant Temperature
Temperature: 108°C - Higher than normal operating range
Penalty: −15 points
Recommendation: Check coolant level, thermostat operation, and cooling fan.
```

### 4. Misfire Detection

**Detection**:
```
IF DTC.code.startsWith("P030") THEN
  Issue: "Engine Misfires Detected"
  Penalty: −30
```

**Example Codes**:
- P0300: Random/Multiple Cylinder Misfire
- P0301-P0308: Cylinder-Specific Misfires

**Example Output**:
```
Issue: Engine Misfires Detected
Found 1 misfire code(s)
Penalty: −30 points
Recommendation: Replace spark plugs. Check ignition coils and fuel injectors.
```

### 5. O2 Sensor Monitoring

**Detection**:
```
IF (o2_voltage < 0.1 OR o2_voltage > 0.9) THEN
  Issue: "O2 Sensor Issue"
  Penalty: −15
```

**Expected Behavior**:
- Normal O2 sensors switch between 0.0-0.8V
- If static, sensor may be faulty
- Common in older vehicles or high-mileage engines

**Example Output**:
```
Issue: O2 Sensor Issue
Sensor 1 voltage: 0.02V - Not switching properly
Penalty: −15 points
Recommendation: O2 sensor may be faulty or have wiring issues. Replace if necessary.
```

### 6. Readiness Monitor Status

**Detection**:
```
IF monitors_not_ready.count > 0 AND 
   monitors_not_ready.count < monitors.count THEN
  Issue: "Readiness Monitors Not Complete"
  Penalty: −20
```

**Typical Monitors**:
- Catalyst Monitor
- Evaporative System
- Oxygen Sensors
- EGR System
- Secondary Air System

**Special Case - Recent Reset**:
```
IF monitors_not_ready.count == monitors.count THEN
  Issue: "Recent System Reset"
  Description: "All monitors reset; codes may have been cleared"
  Penalty: 0 (informational)
  Action: "Perform driving cycle to complete monitors"
```

**Example Output**:
```
Issue: Readiness Monitors Not Complete
2/8 monitors not ready: Catalyst Monitor, Evaporative System Monitor
Penalty: −20 points
Recommendation: Perform driving cycle (highway + city) to set all monitors.
```

## Severity Classification

### Critical Issues (Cause ≥30 point penalty)
- Stored DTC
- Severe fuel trim (>20%)
- Misfire detection
- Multiple issues combined

**User Action**: Immediate repair
**Drive Safety**: Careful operation
**Emissions**: Will fail test

### Warning Issues (Cause 10-25 point penalty)
- Pending DTC
- Moderate fuel trim (±10-20%)
- High coolant temp
- O2 sensor issue
- Incomplete readiness

**User Action**: Schedule service soon
**Drive Safety**: Normal operation
**Emissions**: May fail test

### Informational Issues (0 point penalty)
- Cold start coolant temperature
- Recent monitor reset
- Recommendations

**User Action**: Monitor
**Drive Safety**: No concern
**Emissions**: No impact

## Advanced Analysis Features

### Rolling Average Calculation

For noisy sensor data, apply rolling average:
```dart
double calculateRollingAverage(List<double> values, {int window = 5}) {
  final recent = values.length > window 
    ? values.sublist(values.length - window)
    : values;
  return recent.reduce((a, b) => a + b) / recent.length;
}
```

**Example**:
```
Raw values: [100, 98, 102, 101, 99]
Rolling avg (window=5): 100.0
Smooths sensor fluctuations
```

### Value Normalization

Normalize sensor readings to 0-1 range for comparison:
```dart
double normalize(double value, double min, double max) {
  return ((value - min) / (max - min)).clamp(0.0, 1.0);
}
```

**Example**:
```
RPM: 2000
Min: 0, Max: 8000
Normalized: 0.25 (25% of max)
```

## Data Quality Considerations

### Handling Missing Data
```
IF sensor_reading == null THEN
  SKIP analysis for that sensor
  Log warning
  Continue with available data
```

### Invalid Response Handling
```
IF HEX_response.isEmpty THEN
  Timeout occurred
  Device may be disconnected
  Retry with backoff
```

### Multi-frame CAN Responses
OBD-II responses with >7 data bytes use CAN frames:
```
Frame 1: 10 14 41 0C 1A F8 00 ...  (First 5 data bytes)
Frame 2: 21 FF FF FF FF FF ...      (Continuation, prefix 0x21)
```

The parser automatically handles frame reassembly.

## Customization

### Adjusting Penalties

Edit `lib/core/analysis/health_analysis_engine.dart`:
```dart
static const int storedDTCPenalty = 30;      // ← Adjust here
static const int fuelTrimCaut20Penalty = 25; // ← Or here
```

### Adding New Rules

Example: Battery voltage check
```dart
void _analyzeBatteryVoltage(
  Map<String, double> sensorData,
  int currentScore,
  List<DiagnosticInsight> insights,
) {
  final voltage = sensorData['Control Module Voltage'] ?? 0.0;
  
  if (voltage < 12.0) {
    currentScore -= 20;
    insights.add(DiagnosticInsight(
      title: 'Low Battery Voltage',
      description: 'Voltage: ${voltage.toStringAsFixed(1)}V',
      severityScore: 20,
      recommendation: 'Test battery and alternator',
    ));
  }
}
```

## Testing the Algorithm

### Unit Tests
```bash
flutter test test/health_analysis_test.dart
```

### Test Cases
- Perfect health vehicle (100 points)
- Vehicle with stored DTC (70 points)
- Multiple fuel trim issues (45 points)
- Combined critical issues (<60 points)

### Mock Data

```dart
// Good vehicle
MockOBDData.getGoodVehicleData()

// Caution vehicle  
MockOBDData.getCautionVehicleData()

// High-risk vehicle
MockOBDData.getHighRiskVehicleData()
```

## Performance Impact

- **Scoring**: <10ms per scan
- **Insights generation**: <5ms per scan
- **Memory**: ~2KB per analysis result
- **Storage**: ~500 bytes per historic scan

## References

- [OBD-II Standard (ISO 15031-5)](https://www.obd-codes.com/)
- [SAE J1979 Specification](https://www.sae.org/)
- [Engine Management Diagnostics](https://en.wikipedia.org/wiki/Engine_management)
