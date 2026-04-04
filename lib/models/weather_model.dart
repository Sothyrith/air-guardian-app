class Weather {
  final String city;
  final double tempC;
  final double feelsLikeC;
  final String condition;
  final String iconUrl;
  final int humidity;
  final double windKph;
  final double visibilityKm;
  final double uvIndex;

  Weather({
    required this.city,
    required this.tempC,
    required this.feelsLikeC,
    required this.condition,
    required this.iconUrl,
    required this.humidity,
    required this.windKph,
    required this.visibilityKm,
    required this.uvIndex,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      city: json['location']['name'],
      tempC: json['current']['temp_c'].toDouble(),
      feelsLikeC: json['current']['feelslike_c'].toDouble(),
      condition: json['current']['condition']['text'],
      iconUrl: 'https:${json['current']['condition']['icon']}',
      humidity: json['current']['humidity'],
      windKph: json['current']['wind_kph'].toDouble(),
      visibilityKm: json['current']['vis_km'].toDouble(),
      uvIndex: json['current']['uv'].toDouble(),
    );
  }
}