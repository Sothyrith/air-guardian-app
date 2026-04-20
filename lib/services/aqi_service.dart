import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/city_locations.dart';
import '../models/aqi_model.dart';

class AQIService {
  /// Fetch current air quality for [city] using hardcoded coordinates.
  /// Variables: PM2.5, PM10, NO₂, O₃, CO.
  Future<AQIModel> fetchAQI(String city) async {
    final (lat, lon) = kCityLocations[city] ?? kCityLocations['Phnom Penh']!;

    final uri = Uri.parse(
      'https://air-quality-api.open-meteo.com/v1/air-quality'
          '?latitude=$lat'
          '&longitude=$lon'
          '&current=pm2_5,pm10,nitrogen_dioxide,ozone,carbon_monoxide'
          '&timezone=Asia%2FBangkok',
    );

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('AQI API HTTP ${res.statusCode}');
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return AQIModel.fromOpenMeteo(json);
  }
}