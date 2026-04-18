import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/aqi_model.dart';

class AQIService {
  AQIService({String? token}) : _token = token ?? const String.fromEnvironment('WAQI_TOKEN', defaultValue: '');

  final String _token;

  Future<AQIModel> fetchAQI(String city) async {
    if (_token.isEmpty) {
      throw Exception('Missing WAQI token. Pass --dart-define=WAQI_TOKEN=your_token when running the app.');
    }

    final url = Uri.parse("https://api.waqi.info/feed/${Uri.encodeComponent(city)}/?token=$_token");

    final response = await http
        .get(url)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData['status'] == 'ok') {
        return AQIModel.fromJson(jsonData);
      } else {
        throw Exception("AQI API returned error: ${jsonData['data']}");
      }
    } else {
      throw Exception("Failed to fetch AQI");
    }
  }
}