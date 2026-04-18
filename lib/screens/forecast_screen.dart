import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../services/forecast_service.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';

// ─── Screen ────────────────────────────────────────────────────────────────────

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  // --- services
  final WeatherService _weatherService = WeatherService();
  final ForecastService _forecastService = ForecastService();

  // --- state
  Weather? weather;
  List<DayForecast> forecast = [];
  bool isLoadingWeather = true;
  bool isLoadingForecast = true;

  String currentCity = "Phnom Penh";
  int _selectedIndex = 2;
  Timer? _timer;

  // ── lifecycle ────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _fetchAll();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) => _fetchAll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    await Future.wait([_fetchWeather(), _fetchForecast()]);
  }

  Future<void> _fetchWeather() async {
    try {
      final data = await _weatherService.fetchWeather(currentCity);
      if (mounted) setState(() { weather = data; isLoadingWeather = false; });
    } catch (_) {
      if (mounted) setState(() => isLoadingWeather = false);
    }
  }

  Future<void> _fetchForecast() async {
    try {
      final data = await _forecastService.fetchForecast();
      if (mounted) setState(() { forecast = data; isLoadingForecast = false; });
    } catch (_) {
      if (mounted) setState(() => isLoadingForecast = false);
    }
  }

  // ── nav ──────────────────────────────────────────────────────────────────────

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/'); break;
      case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
      case 2: break;
      case 3: Navigator.pushReplacementNamed(context, '/awareness'); break;
      case 4: Navigator.pushReplacementNamed(context, '/health'); break;
    }
  }

  void _onAITap() {
    if (AuthService().isLoggedIn) {
      Navigator.pushNamed(context, '/ai-assistant');
    } else {
      Navigator.pushNamed(context, '/login');
    }
  }

  // ── gradient (same logic as HomeScreen) ─────────────────────────────────────

  LinearGradient _getBackgroundGradient() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2C7A7B), Color(0xFF5A67D8), Color(0xFF1A5276)],
      );
    } else if (hour >= 12 && hour < 17) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.5, 1.0],
        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFFDBEAFE)],
      );
    } else if (hour >= 17 && hour < 20) {
      return const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFFda1b60), Color(0xFFff8a00)],
      );
    } else {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      );
    }
  }

  // ── app bar (same as HomeScreen) ─────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    final topColor = _getBackgroundGradient().colors.first;

    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: AppBar(
        backgroundColor: topColor,
        elevation: 4,
        shadowColor: Colors.black87,
        automaticallyImplyLeading: false,
        centerTitle: true,

        // 👇 ADD THIS (back button)
        leading: GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/home'), // or pushReplacementNamed if needed
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
        ),

        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.4),
                Colors.transparent,
              ],
            ),
          ),
        ),

        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                weather?.city ?? currentCity,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/login'),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── helpers ───────────────────────────────────────────────────────────────────

  double get _weekHigh =>
      forecast.isEmpty ? 0 : forecast.map((d) => d.maxC).reduce((a, b) => a > b ? a : b);

  double get _weekLow =>
      forecast.isEmpty ? 0 : forecast.map((d) => d.minC).reduce((a, b) => a < b ? a : b);

  // ── build ─────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final bool showInitialLoading = isLoadingWeather && isLoadingForecast;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: showInitialLoading ? null : _buildAppBar(),
      floatingActionButton: AIButton(onPressed: _onAITap),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: _getBackgroundGradient()),
        child: SafeArea(
          child: showInitialLoading
              ? const Center(
              child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 6),

                // ── Current weather hero (mirrors HomeScreen) ────────
                if (weather != null)
                  _buildWeatherHero()
                else if (!isLoadingWeather)
                  _buildWeatherUnavailableCard(),

                const SizedBox(height: 30),

                // ── Temperature Trend Card ───────────────────────────
                if (forecast.isNotEmpty)
                  _buildTrendCard()
                else if (!isLoadingForecast)
                  _buildForecastUnavailableCard(
                    title: '7-Day Forecast Unavailable',
                    message: 'We could not load the forecast right now. Please try again later.',
                  ),

                const SizedBox(height: 20),

                // ── 7-Day Forecast Table ─────────────────────────────
                if (forecast.isNotEmpty) _buildForecastTable(),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── weather hero ─────────────────────────────────────────────────────────────

  Widget _buildWeatherHero() {
    return Column(
      children: [
        Icon(weather!.iconData, size: 100, color: Colors.white),
        const SizedBox(height: 5),
        Text(
          "${weather!.tempC.round()}°",
          style: const TextStyle(
              fontSize: 72, fontWeight: FontWeight.w300, color: Colors.white),
        ),
        Text(
          weather!.condition,
          style: const TextStyle(
              fontSize: 32, fontWeight: FontWeight.w300, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          "Feels like ${weather!.feelsLikeC.round()}°",
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.w300, color: Colors.white),
        ),
        const SizedBox(height: 16),

        // week high / low summary
        if (forecast.isNotEmpty)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildWeekStat(Icons.arrow_upward_rounded,
                  "${_weekHigh.round()}°", "Week High"),
              _buildStatDivider(),
              _buildWeekStat(Icons.arrow_downward_rounded,
                  "${_weekLow.round()}°", "Week Low"),
            ],
          ),

        const SizedBox(height: 16),

        // humidity / wind / visibility row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMiniStat(
                Icons.water_drop_outlined, "${weather!.humidity}%"),
            _buildDivider(),
            _buildMiniStat(
                Icons.air, "${weather!.windKph.round()} km/h"),
            _buildDivider(),
            _buildMiniStat(Icons.remove_red_eye_outlined,
                "${weather!.visibilityKm.round()} km"),
          ],
        ),
      ],
    );
  }

  // ── trend card ────────────────────────────────────────────────────────────────

  Widget _buildTrendCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "TEMPERATURE TREND",
            style: TextStyle(
              color: Colors.black54,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: _TrendChart(days: forecast),
          ),
          const SizedBox(height: 8),
          // legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendDot(Colors.red.shade400, "High"),
              const SizedBox(width: 24),
              _buildLegendDot(Colors.blue.shade400, "Low"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: Colors.black54, fontSize: 13)),
      ],
    );
  }

  // ── forecast table ────────────────────────────────────────────────────────────

  Widget _buildForecastTable() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(
              "7-DAY FORECAST",
              style: TextStyle(
                color: Colors.black54,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          ...List.generate(forecast.length, (i) {
            final day = forecast[i];
            final isLast = i == forecast.length - 1;
            return Column(
              children: [
                _buildForecastRow(day),
                if (!isLast)
                  const Divider(
                      height: 1, thickness: 0.5,
                      indent: 20, endIndent: 20,
                      color: Colors.black12),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildForecastRow(DayForecast day) {
    // proportional bar inside the row
    final double barMax = _weekHigh;
    final double barMin = _weekLow;
    final double range = barMax - barMin == 0 ? 1 : barMax - barMin;
    final double startFrac = (day.minC - barMin) / range;
    final double widthFrac = (day.maxC - day.minC) / range;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // day label
          SizedBox(
            width: 40,
            child: Text(
              day.day,
              style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
          ),
          // date label
          SizedBox(
            width: 52,
            child: Text(
              day.date,
              style: const TextStyle(color: Colors.black45, fontSize: 13),
            ),
          ),
          // min temp
          SizedBox(
            width: 38,
            child: Text(
              "${day.minC.round()}°",
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: Colors.blueAccent,
                  fontSize: 15,
                  fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          // proportional gradient bar
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final total = constraints.maxWidth;
                return Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Positioned(
                      left: total * startFrac,
                      child: Container(
                        height: 6,
                        width: total * widthFrac.clamp(0.04, 1.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.blue.shade300,
                              Colors.orange.shade400,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          // max temp
          SizedBox(
            width: 38,
            child: Text(
              "${day.maxC.round()}°",
              style: const TextStyle(
                  color: Colors.deepOrange,
                  fontSize: 15,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // ── small helpers ─────────────────────────────────────────────────────────────

  Widget _buildWeekStat(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500)),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 32,
      width: 0.6,
      color: Colors.white30,
      margin: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  Widget _buildMiniStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 19),
        const SizedBox(width: 6),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 28,
      width: 0.6,
      color: Colors.white30,
      margin: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  Widget _buildWeatherUnavailableCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: const Column(
        children: [
          Icon(Icons.cloud_off_outlined, color: Colors.white70, size: 64),
          SizedBox(height: 12),
          Text(
            'Current weather unavailable',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'The 7-day forecast can still load below.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastUnavailableCard({
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Icon(Icons.calendar_month_outlined, color: Colors.white70, size: 64),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ─── Custom line-chart painter (no third-party package) ───────────────────────

class _TrendChart extends StatelessWidget {
  final List<DayForecast> days;
  const _TrendChart({required this.days});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrendPainter(days: days),
      child: const SizedBox.expand(),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<DayForecast> days;

  _TrendPainter({required this.days});

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;

    const double padLeft = 32;
    const double padRight = 16;
    const double padTop = 24;
    const double padBottom = 28;

    final double chartW = size.width - padLeft - padRight;
    final double chartH = size.height - padTop - padBottom;

    // value range
    final allTemps = [...days.map((d) => d.maxC), ...days.map((d) => d.minC)];
    final double minV = allTemps.reduce((a, b) => a < b ? a : b) - 2;
    final double maxV = allTemps.reduce((a, b) => a > b ? a : b) + 2;
    final double valRange = maxV - minV;

    double xOf(int i) => padLeft + i * chartW / (days.length - 1);
    double yOf(double v) => padTop + chartH * (1 - (v - minV) / valRange);

    // ── grid lines ────────────────────────────────────────────────────────────
    final gridPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.07)
      ..strokeWidth = 1;

    for (int i = 0; i < days.length; i++) {
      final x = xOf(i);
      canvas.drawLine(
          Offset(x, padTop), Offset(x, padTop + chartH), gridPaint);
    }

    // ── filled area between high & low ────────────────────────────────────────
    final fillPath = Path();
    fillPath.moveTo(xOf(0), yOf(days[0].maxC));
    for (int i = 1; i < days.length; i++) {
      fillPath.lineTo(xOf(i), yOf(days[i].maxC));
    }
    for (int i = days.length - 1; i >= 0; i--) {
      fillPath.lineTo(xOf(i), yOf(days[i].minC));
    }
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.orange.withValues(alpha: 0.15),
            Colors.blue.withValues(alpha: 0.10),
          ],
        ).createShader(
            Rect.fromLTWH(padLeft, padTop, chartW, chartH)),
    );

    // ── high line ─────────────────────────────────────────────────────────────
    final highPaint = Paint()
      ..color = Colors.red.shade400
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final highPath = Path()..moveTo(xOf(0), yOf(days[0].maxC));
    for (int i = 1; i < days.length; i++) {
      highPath.lineTo(xOf(i), yOf(days[i].maxC));
    }
    canvas.drawPath(highPath, highPaint);

    // ── low line ──────────────────────────────────────────────────────────────
    final lowPaint = Paint()
      ..color = Colors.blue.shade400
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final lowPath = Path()..moveTo(xOf(0), yOf(days[0].minC));
    for (int i = 1; i < days.length; i++) {
      lowPath.lineTo(xOf(i), yOf(days[i].minC));
    }
    canvas.drawPath(lowPath, lowPaint);

    // ── dots & labels ─────────────────────────────────────────────────────────
    final dotPaintHigh = Paint()..color = Colors.red.shade400;
    final dotPaintLow = Paint()..color = Colors.blue.shade400;

    final textStyleHigh = TextStyle(
        color: Colors.red.shade600,
        fontSize: 10,
        fontWeight: FontWeight.bold);
    final textStyleLow = TextStyle(
        color: Colors.blue.shade600,
        fontSize: 10,
        fontWeight: FontWeight.bold);
    final textStyleDay = const TextStyle(
        color: Colors.black54, fontSize: 10, fontWeight: FontWeight.w500);

    for (int i = 0; i < days.length; i++) {
      final x = xOf(i);
      final yH = yOf(days[i].maxC);
      final yL = yOf(days[i].minC);

      // dots
      canvas.drawCircle(Offset(x, yH), 4, dotPaintHigh);
      canvas.drawCircle(Offset(x, yH), 2,
          Paint()..color = Colors.white);
      canvas.drawCircle(Offset(x, yL), 4, dotPaintLow);
      canvas.drawCircle(Offset(x, yL), 2,
          Paint()..color = Colors.white);

      // temp labels
      _drawText(canvas, "${days[i].maxC.round()}°",
          Offset(x, yH - 14), textStyleHigh);
      _drawText(canvas, "${days[i].minC.round()}°",
          Offset(x, yL + 4), textStyleLow);

      // day labels at bottom
      _drawText(canvas, days[i].day,
          Offset(x, padTop + chartH + 6), textStyleDay);
    }
  }

  void _drawText(Canvas canvas, String text, Offset origin, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(origin.dx - tp.width / 2, origin.dy));
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.days != days;
}