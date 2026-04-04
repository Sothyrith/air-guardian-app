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

  factory AQIModel.fromJson(Map<String, dynamic> json) {
    // AQICN often sends "-" for missing data, parse safely
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    final iaqi = json['data']['iaqi'] ?? {};

    return AQIModel(
      aqi: parseInt(json['data']['aqi']),
      pm25: parseDouble(iaqi['pm25']?['v']),
      pm10: parseDouble(iaqi['pm10']?['v']),
      no2: parseDouble(iaqi['no2']?['v']),
      o3: parseDouble(iaqi['o3']?['v']),
      co: parseDouble(iaqi['co']?['v']),
    );
  }
}