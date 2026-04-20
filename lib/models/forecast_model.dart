class DayForecast {
  final String day;   // e.g. "Mon"
  final String date;  // e.g. "Apr 07"
  final double maxC;
  final double minC;

  const DayForecast({
    required this.day,
    required this.date,
    required this.maxC,
    required this.minC,
  });

  factory DayForecast.fromJson(Map<String, dynamic> json) => DayForecast(
    day:  json['day']  as String,
    date: json['date'] as String,
    maxC: (json['maxC'] as num).toDouble(),
    minC: (json['minC'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'day':  day,
    'date': date,
    'maxC': maxC,
    'minC': minC,
  };

  @override
  String toString() =>
      'DayForecast(day: $day, date: $date, maxC: $maxC, minC: $minC)';
}