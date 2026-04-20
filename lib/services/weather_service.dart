import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/city_locations.dart';
import '../models/weather_model.dart';

class WeatherService {
  Future<Weather> fetchWeather(String city) async {
    final (lat, lon) = kCityLocations[city] ?? kCityLocations['Phnom Penh']!;

    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=$lat'
          '&longitude=$lon'
          '&current=temperature_2m,apparent_temperature,'
          'relative_humidity_2m,wind_speed_10m,'
          'weather_code,visibility,uv_index,precipitation'
          '&daily=temperature_2m_max,temperature_2m_min'
          '&timezone=Asia%2FBangkok',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('WeatherService: HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Weather.fromOpenMeteo(data, city);
  }
}