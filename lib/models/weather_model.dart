import 'package:flutter/material.dart';
import 'package:weather_icons/weather_icons.dart';

class Weather {
  final String city;
  final double tempC;
  final double feelsLikeC;
  final String condition;
  final IconData iconData;
  final int humidity;
  final double windKph;
  final double visibilityKm;
  final double uvIndex;
  final double precipitationMm;
  final double maxTempC;
  final double minTempC;
  final int weatherCode; // stored for serialization

  Weather({
    required this.city,
    required this.tempC,
    required this.feelsLikeC,
    required this.condition,
    required this.iconData,
    required this.humidity,
    required this.windKph,
    required this.visibilityKm,
    required this.uvIndex,
    required this.precipitationMm,
    required this.maxTempC,
    required this.minTempC,
    required this.weatherCode,
  });

  factory Weather.fromOpenMeteo(Map<String, dynamic> json, String city) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    final code = (current['weather_code'] as num).toInt();

    return Weather(
      city: city,
      tempC: (current['temperature_2m'] as num).toDouble(),
      feelsLikeC: (current['apparent_temperature'] as num).toDouble(),
      condition: _wmoCondition(code),
      iconData: _wmoIcon(code),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      windKph: (current['wind_speed_10m'] as num).toDouble(),
      visibilityKm: (current['visibility'] as num).toDouble() / 1000.0,
      uvIndex: (current['uv_index'] as num).toDouble(),
      precipitationMm: ((current['precipitation'] ?? 0) as num).toDouble(),
      maxTempC: ((daily['temperature_2m_max'] as List).first as num).toDouble(),
      minTempC: ((daily['temperature_2m_min'] as List).first as num).toDouble(),
      weatherCode: code,
    );
  }

  /// Deserialize from cache (JSON map stored in SharedPreferences).
  factory Weather.fromJson(Map<String, dynamic> json) {
    final code = (json['weatherCode'] as num).toInt();
    return Weather(
      city: json['city'] as String,
      tempC: (json['tempC'] as num).toDouble(),
      feelsLikeC: (json['feelsLikeC'] as num).toDouble(),
      condition: _wmoCondition(code),   // re-derived so strings stay in sync
      iconData: _wmoIcon(code),         // re-derived; IconData isn't serializable
      humidity: (json['humidity'] as num).toInt(),
      windKph: (json['windKph'] as num).toDouble(),
      visibilityKm: (json['visibilityKm'] as num).toDouble(),
      uvIndex: (json['uvIndex'] as num).toDouble(),
      precipitationMm: (json['precipitationMm'] as num).toDouble(),
      maxTempC: (json['maxTempC'] as num).toDouble(),
      minTempC: (json['minTempC'] as num).toDouble(),
      weatherCode: code,
    );
  }

  /// Serialize to a plain map for caching in SharedPreferences.
  Map<String, dynamic> toJson() => {
    'city': city,
    'tempC': tempC,
    'feelsLikeC': feelsLikeC,
    'humidity': humidity,
    'windKph': windKph,
    'visibilityKm': visibilityKm,
    'uvIndex': uvIndex,
    'precipitationMm': precipitationMm,
    'maxTempC': maxTempC,
    'minTempC': minTempC,
    'weatherCode': weatherCode, // only primitive we need to restore everything
  };

  // ─── WMO helpers ──────────────────────────────────────────────────────────

  static String _wmoCondition(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code <= 48) return 'Foggy';
    if (code <= 55) return 'Drizzle';
    if (code <= 57) return 'Freezing Drizzle';
    if (code <= 65) return 'Rain';
    if (code <= 67) return 'Freezing Rain';
    if (code <= 75) return 'Snow';
    if (code == 77) return 'Snow Grains';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code == 95) return 'Thunderstorm';
    if (code <= 99) return 'Thunderstorm with Hail';
    return 'Unknown';
  }

  static IconData _wmoIcon(int code) {
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour < 19;

    if (code == 0) return isDay ? WeatherIcons.day_sunny : WeatherIcons.night_clear;
    if (code <= 2) return isDay ? WeatherIcons.day_cloudy : WeatherIcons.night_alt_cloudy;
    if (code == 3) return WeatherIcons.cloudy;
    if (code <= 48) return isDay ? WeatherIcons.day_fog : WeatherIcons.night_fog;
    if (code <= 55) return isDay ? WeatherIcons.day_sprinkle : WeatherIcons.night_alt_sprinkle;
    if (code <= 57) return WeatherIcons.sleet;
    if (code <= 65) return isDay ? WeatherIcons.day_rain : WeatherIcons.night_alt_rain;
    if (code <= 67) return WeatherIcons.rain_mix;
    if (code <= 75) return isDay ? WeatherIcons.day_snow : WeatherIcons.night_alt_snow;
    if (code == 77) return WeatherIcons.snowflake_cold;
    if (code <= 82) return isDay ? WeatherIcons.day_showers : WeatherIcons.night_alt_showers;
    if (code <= 86) return isDay ? WeatherIcons.day_snow : WeatherIcons.night_alt_snow;
    if (code == 95) return isDay ? WeatherIcons.day_thunderstorm : WeatherIcons.night_alt_thunderstorm;
    return isDay ? WeatherIcons.day_hail : WeatherIcons.night_alt_hail;
  }

  static List<Color> _wmoGradient(int code) {
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour < 19;

    if (code == 0) {
      // Clear sky
      return isDay
          ? [const Color(0xFFFFD700), const Color(0xFFFF8C00)] // sunny yellow-orange
          : [const Color(0xFFB0C4DE), const Color(0xFF4A6FA5)]; // night steel blue
    }
    if (code <= 2) {
      // Partly cloudy
      return isDay
          ? [const Color(0xFFFFD700), const Color(0xFF90CAF9)]
          : [const Color(0xFF78909C), const Color(0xFF37474F)];
    }
    if (code == 3) {
      // Overcast
      return [const Color(0xFFB0BEC5), const Color(0xFF607D8B)];
    }
    if (code <= 48) {
      // Foggy
      return [const Color(0xFFCFD8DC), const Color(0xFF90A4AE)];
    }
    if (code <= 55) {
      // Drizzle
      return [const Color(0xFF81D4FA), const Color(0xFF0288D1)];
    }
    if (code <= 57) {
      // Freezing drizzle
      return [const Color(0xFFB3E5FC), const Color(0xFF4FC3F7)];
    }
    if (code <= 65) {
      // Rain
      return [const Color(0xFF42A5F5), const Color(0xFF1565C0)];
    }
    if (code <= 67) {
      // Freezing rain
      return [const Color(0xFF80DEEA), const Color(0xFF00838F)];
    }
    if (code <= 75) {
      // Snow
      return [const Color(0xFFE3F2FD), const Color(0xFF90CAF9)];
    }
    if (code == 77) {
      // Snow grains
      return [const Color(0xFFE1F5FE), const Color(0xFF81D4FA)];
    }
    if (code <= 82) {
      // Rain showers
      return [const Color(0xFF64B5F6), const Color(0xFF1976D2)];
    }
    if (code <= 86) {
      // Snow showers
      return [const Color(0xFFE0F7FA), const Color(0xFF80DEEA)];
    }
    if (code == 95) {
      // Thunderstorm
      return [const Color(0xFF7E57C2), const Color(0xFF1A237E)];
    }
    // Thunderstorm with hail
    return [const Color(0xFF9575CD), const Color(0xFF311B92)];
  }

  List<Color> get iconGradient => _wmoGradient(weatherCode);
}