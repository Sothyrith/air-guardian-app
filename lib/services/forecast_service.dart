import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/forecast_model.dart';

class ForecastService {
  static const double _lat = 11.5625;
  static const double _lon = 104.916;

  Future<List<DayForecast>> fetchForecast() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
          '?latitude=$_lat'
          '&longitude=$_lon'
          '&daily=temperature_2m_max,temperature_2m_min'
          '&timezone=Asia%2FBangkok'
          '&forecast_days=7',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('ForecastService: HTTP ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final dates = List<String>.from(daily['time'] as List);
    final maxTemps = List<double>.from(
        (daily['temperature_2m_max'] as List)
            .map((e) => (e as num).toDouble()));
    final minTemps = List<double>.from(
        (daily['temperature_2m_min'] as List)
            .map((e) => (e as num).toDouble()));

    return List.generate(dates.length, (i) {
      final dt = DateTime.parse(dates[i]);
      return DayForecast(
        day: _weekday(dt.weekday),
        date: '${_month(dt.month)} ${dt.day}',
        maxC: maxTemps[i],
        minC: minTemps[i],
      );
    });
  }

  static String _weekday(int w) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][w - 1];

  static String _month(int m) =>
      const ['Jan','Feb','Mar','Apr','May','Jun',
        'Jul','Aug','Sep','Oct','Nov','Dec'][m - 1];
}