import 'dart:async';

import '../models/aqi_model.dart';
import '../models/chat_context_snapshot.dart';
import '../models/location_context.dart';
import '../models/weather_model.dart';
import 'aqi_service.dart';
import 'weather_service.dart';

class ChatContextService {
  ChatContextService({AQIService? aqiService, WeatherService? weatherService})
      : _aqiService = aqiService ?? AQIService(),
        _weatherService = weatherService ?? WeatherService();

  final AQIService _aqiService;
  final WeatherService _weatherService;

  static const Map<String, int> _cityFallbackAqi = {
    'phnom penh': 156,
  };

  Future<ChatContextSnapshot> buildSnapshot({
    required String city,
    LocationContext? location,
  }) async {
    AQIModel? aqi;
    Weather? weather;

    final results = await Future.wait<dynamic>([
      _safeFetch(() => _aqiService.fetchAQI(city)),
      _safeFetch(() => _weatherService.fetchWeather(city)),
    ]);

    if (results[0] is AQIModel) {
      aqi = results[0] as AQIModel;
    }
    if (results[1] is Weather) {
      weather = results[1] as Weather;
    }

    final int? resolvedAqi = aqi?.aqi ?? _cityFallbackAqi[city.toLowerCase()];

    return ChatContextSnapshot(
      city: city,
      location: location,
      aqi: resolvedAqi,
      aqiLabel: resolvedAqi == null ? null : _aqiLabel(resolvedAqi),
      pollutants: aqi == null
          ? null
          : {
              'pm25': aqi.pm25,
              'pm10': aqi.pm10,
              'co': aqi.co,
              'no2': aqi.no2,
              'o3': aqi.o3,
            },
      temperatureC: weather?.tempC,
      weatherCondition: weather?.condition,
    );
  }

  Future<T?> _safeFetch<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (_) {
      return null;
    }
  }

  String _aqiLabel(int aqi) {
    if (aqi <= 50) return 'Good';
    if (aqi <= 100) return 'Moderate';
    if (aqi <= 150) return 'Unhealthy for Sensitive Groups';
    if (aqi <= 200) return 'Unhealthy';
    if (aqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }
}
