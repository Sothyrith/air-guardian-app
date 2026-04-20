class AQIModel {
  final int aqi;
  final double pm25;
  final double pm10;
  final double no2;
  final double o3;
  final double co;

  AQIModel({
    required this.aqi,
    required this.pm25,
    required this.pm10,
    required this.no2,
    required this.o3,
    required this.co,
  });

  /// Build from Open-Meteo air quality current values.
  /// AQI is calculated from PM2.5 using the US EPA breakpoints
  /// (the most widely used standard).
  factory AQIModel.fromOpenMeteo(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;

    final pm25 = _toDouble(current['pm2_5']);
    final pm10 = _toDouble(current['pm10']);
    final no2  = _toDouble(current['nitrogen_dioxide']);
    final o3   = _toDouble(current['ozone']);
    final co   = _toDouble(current['carbon_monoxide']) / 1000.0; // µg/m³ → mg/m³ ≈ ppm rough

    return AQIModel(
      aqi:  _pm25ToAQI(pm25),
      pm25: pm25,
      pm10: pm10,
      no2:  no2,
      o3:   o3,
      co:   co,
    );
  }

  /// Deserialize from SharedPreferences cache.
  factory AQIModel.fromJson(Map<String, dynamic> json) {
    return AQIModel(
      aqi:  (json['aqi']  as num).toInt(),
      pm25: (json['pm25'] as num).toDouble(),
      pm10: (json['pm10'] as num).toDouble(),
      no2:  (json['no2']  as num).toDouble(),
      o3:   (json['o3']   as num).toDouble(),
      co:   (json['co']   as num).toDouble(),
    );
  }

  /// Serialize to SharedPreferences cache.
  Map<String, dynamic> toJson() => {
    'aqi':  aqi,
    'pm25': pm25,
    'pm10': pm10,
    'no2':  no2,
    'o3':   o3,
    'co':   co,
  };

  // ─── Helpers ──────────────────────────────────────────────────────────────

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  /// US EPA PM2.5 → AQI linear interpolation.
  static int _pm25ToAQI(double pm25) {
    // Breakpoints: [pm25_low, pm25_high, aqi_low, aqi_high]
    const bp = [
      [0.0,   12.0,  0,   50],
      [12.1,  35.4,  51,  100],
      [35.5,  55.4,  101, 150],
      [55.5,  150.4, 151, 200],
      [150.5, 250.4, 201, 300],
      [250.5, 350.4, 301, 400],
      [350.5, 500.4, 401, 500],
    ];

    for (final b in bp) {
      final cLow  = b[0] as double;
      final cHigh = b[1] as double;
      final iLow  = b[2] as int;
      final iHigh = b[3] as int;
      if (pm25 <= cHigh) {
        return ((iHigh - iLow) / (cHigh - cLow) * (pm25 - cLow) + iLow)
            .round()
            .clamp(0, 500);
      }
    }
    return 500;
  }
}