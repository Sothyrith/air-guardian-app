import 'location_context.dart';

class ChatContextSnapshot {
  ChatContextSnapshot({
    required this.city,
    this.location,
    this.aqi,
    this.aqiLabel,
    this.pollutants,
    this.temperatureC,
    this.weatherCondition,
    DateTime? generatedAt,
  }) : generatedAt = generatedAt ?? DateTime.now();

  final String city;
  final LocationContext? location;
  final int? aqi;
  final String? aqiLabel;
  final Map<String, double>? pollutants;
  final double? temperatureC;
  final String? weatherCondition;
  final DateTime generatedAt;

  Map<String, dynamic> toMap() {
    return {
      'city': city,
      'aqi': aqi,
      'aqiLabel': aqiLabel,
      'pollutants': pollutants,
      'temperatureC': temperatureC,
      'weatherCondition': weatherCondition,
      'generatedAt': generatedAt.toIso8601String(),
      if (location != null) 'location': location!.toMap(),
    };
  }
}
