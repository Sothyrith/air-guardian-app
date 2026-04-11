class DayForecast {
  final String day;    // e.g. "Mon"
  final String date;   // e.g. "Apr 07"
  final double maxC;
  final double minC;

  const DayForecast({
    required this.day,
    required this.date,
    required this.maxC,
    required this.minC,
  });

  @override
  String toString() =>
      'DayForecast(day: $day, date: $date, maxC: $maxC, minC: $minC)';
}