import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  final String apiKey = "2cee76f781244fe392882552260104";
  final String baseUrl = "https://api.weatherapi.com/v1";

  Future<Weather> fetchWeather(String city) async {
    final url = Uri.parse("$baseUrl/current.json?key=$apiKey&q=$city");
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Weather.fromJson(data);
    } else {
      throw Exception("Failed to load weather data");
    }
  }
}