import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../models/aqi_model.dart';
import '../models/forecast_model.dart';
import '../providers/city_provider.dart';
import '../services/weather_service.dart';
import '../services/aqi_service.dart';
import '../services/forecast_service.dart';

class WeatherProvider extends ChangeNotifier {
  static final WeatherProvider instance = WeatherProvider._();
  WeatherProvider._();

  final _weatherService  = WeatherService();
  final _aqiService      = AQIService();
  final _forecastService = ForecastService();

  Weather?          weather;
  AQIModel?         aqi;
  List<DayForecast> forecast = [];

  bool isLoading         = false;
  bool isOffline         = false;
  bool weatherFromCache  = false;
  bool aqiFromCache      = false;
  bool forecastFromCache = false;

  DateTime? lastUpdated;
  Timer? _timer;

  static const _kTimeout = Duration(seconds: 10);

  String get currentCity => CityProvider.instance.city;

  void init() {
    _fetchAll();
    _timer ??= Timer.periodic(const Duration(minutes: 30), (_) => _fetchAll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchIfNeeded() async {
    if (lastUpdated != null &&
        DateTime.now().difference(lastUpdated!) < const Duration(minutes: 30)) {
      return;
    }
    await _fetchAll();
  }

  Future<void> onCityChanged() async {
    lastUpdated = null;
    await _fetchAll();
  }

  // Safe fetch helpers — always resolve, never throw

  Future<Weather?> _fetchWeatherSafe(String city) async {
    try {
      return await _weatherService.fetchWeather(city).timeout(_kTimeout);
    } catch (_) {
      return null;
    }
  }

  Future<AQIModel?> _fetchAQISafe(String city) async {
    try {
      return await _aqiService.fetchAQI(city).timeout(_kTimeout);
    } catch (_) {
      return null;
    }
  }

  Future<List<DayForecast>?> _fetchForecastSafe(String city) async {
    try {
      return await _forecastService.fetchForecast(city).timeout(_kTimeout);
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetchAll() async {
    isLoading = true;
    notifyListeners();

    final city = currentCity;

    final weatherResult  = await _fetchWeatherSafe(city);
    final aqiResult      = await _fetchAQISafe(city);
    final forecastResult = await _fetchForecastSafe(city);

    final prefs = await SharedPreferences.getInstance();
    weatherFromCache  = false;
    aqiFromCache      = false;
    forecastFromCache = false;

    // Weather
    if (weatherResult != null) {
      weather = weatherResult;
      await prefs.setString('weather_$city', jsonEncode(weather!.toJson()));
    } else {
      weatherFromCache = true;
      final raw = prefs.getString('weather_$city');
      if (raw != null) {
        try { weather = Weather.fromJson(jsonDecode(raw)); } catch (_) { weather = null; }
      } else {
        weather = null;
      }
    }

    // AQI
    if (aqiResult != null) {
      aqi = aqiResult;
      await prefs.setString('aqi_$city', jsonEncode(aqi!.toJson()));
    } else {
      aqiFromCache = true;
      final raw = prefs.getString('aqi_$city');
      if (raw != null) {
        try { aqi = AQIModel.fromJson(jsonDecode(raw)); } catch (_) { aqi = null; }
      } else {
        aqi = null;
      }
    }

    // Forecast
    if (forecastResult != null) {
      forecast = forecastResult;
      await prefs.setString('forecast_$city',
          jsonEncode(forecast.map((d) => d.toJson()).toList()));
    } else {
      forecastFromCache = true;
      final raw = prefs.getString('forecast_$city');
      if (raw != null) {
        try {
          forecast = (jsonDecode(raw) as List)
              .map((e) => DayForecast.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) { forecast = []; }
      } else {
        forecast = [];
      }
    }

    // Timestamps
    final anySucceeded = weatherResult != null || aqiResult != null || forecastResult != null;
    if (anySucceeded) {
      lastUpdated = DateTime.now();
      await prefs.setString('cache_time_$city', DateTime.now().toIso8601String());
    } else {
      final tRaw = prefs.getString('cache_time_$city');
      if (tRaw != null) lastUpdated = DateTime.tryParse(tRaw);
    }

    isOffline = weatherFromCache && aqiFromCache && forecastFromCache;

    isLoading = false;
    notifyListeners();
  }

  String formatLastUpdated() {
    if (lastUpdated == null) return 'Cached data';
    final diff = DateTime.now().difference(lastUpdated!);
    if (diff.inMinutes < 60) return 'Last updated ${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return 'Last updated ${diff.inHours}h ago';
    return 'Last updated ${diff.inDays}d ago';
  }
}