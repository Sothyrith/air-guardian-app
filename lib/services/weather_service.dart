import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const Map<String, _CityLocation> _cityLocations = {
    'Phnom Penh': _CityLocation(11.5564, 104.9282),
    'Siem Reap': _CityLocation(13.3671, 103.8448),
    'Battambang': _CityLocation(13.0957, 103.2022),
    'Sihanoukville': _CityLocation(10.6250, 103.5236),
    'Kampong Cham': _CityLocation(11.9934, 105.4635),
    'Takeo': _CityLocation(10.9908, 104.7850),
    'Kampot': _CityLocation(10.6104, 104.1815),
    'Kratie': _CityLocation(12.4881, 106.0188),
    'Kampong Thom': _CityLocation(12.7112, 104.8887),
    'Kandal': _CityLocation(11.2230, 105.1259),
    'Prey Veng': _CityLocation(11.4868, 105.3253),
    'Svay Rieng': _CityLocation(11.0879, 105.7994),
    'Pursat': _CityLocation(12.5388, 103.9192),
    'Kampong Speu': _CityLocation(11.4550, 104.5247),
    'Kampong Chhnang': _CityLocation(12.2500, 104.6667),
    'Banteay Meanchey': _CityLocation(13.5859, 102.9737),
    'Koh Kong': _CityLocation(11.6153, 102.9838),
    'Mondulkiri': _CityLocation(12.4558, 107.2007),
    'Ratanakiri': _CityLocation(13.7394, 106.9873),
    'Stung Treng': _CityLocation(13.5259, 105.9683),
    'Kep': _CityLocation(10.4829, 104.3167),
    'Pailin': _CityLocation(12.8489, 102.6093),
    'Oddar Meanchey': _CityLocation(14.1603, 103.5176),
    'Preah Vihear': _CityLocation(13.7910, 104.9805),
    'Tboung Khmum': _CityLocation(11.8897, 105.5728),
  };

  Future<Weather> fetchWeather(String city) async {
    final location =
        _cityLocations[city] ?? _cityLocations['Phnom Penh']!;

    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=${location.lat}'
          '&longitude=${location.lon}'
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

class _CityLocation {
  final double lat;
  final double lon;

  const _CityLocation(this.lat, this.lon);
}