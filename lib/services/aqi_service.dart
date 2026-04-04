import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/aqi_model.dart';

class AQIService {
  // Replace with your AQICN token
  static const _token = "YOUR API KEY HERE";

  Future<AQIModel> fetchAQI(String city) async {
    final url = Uri.parse("https://api.waqi.info/feed/$city/?token=$_token");

    final response = await http.get(url);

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