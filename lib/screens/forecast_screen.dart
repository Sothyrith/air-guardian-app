import 'package:flutter/material.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../widgets/city_picker_widget.dart';
import '../widgets/profile_drawer.dart';
import '../widgets/gradient_weather_icon.dart';

class ForecastScreen extends StatefulWidget {
  const ForecastScreen({super.key});

  @override
  State<ForecastScreen> createState() => _ForecastScreenState();
}

class _ForecastScreenState extends State<ForecastScreen> {
  int _selectedIndex = 2;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String get currentCity => CityProvider.instance.city;

  @override
  void initState() {
    super.initState();
    WeatherProvider.instance.fetchIfNeeded();
    WeatherProvider.instance.addListener(_onUpdate);
  }

  @override
  void dispose() {
    WeatherProvider.instance.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _onCitySelected(String city) {
    CityProvider.instance.setCity(city);
    WeatherProvider.instance.onCityChanged();
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/home'); break;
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

  // ─── Gradient ──────────────────────────────────────────────────────────────
  LinearGradient _getBackgroundGradient() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF2C7A7B), Color(0xFF5A67D8), Color(0xFF1A5276)],
      );
    } else if (hour >= 12 && hour < 17) {
      return const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        stops: [0.0, 0.5, 1.0],
        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFFDBEAFE)],
      );
    } else if (hour >= 17 && hour < 20) {
      return const LinearGradient(
        begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0xFFda1b60), Color(0xFFff8a00)],
      );
    } else {
      return const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      );
    }
  }

  double get _weekHigh => WeatherProvider.instance.forecast.isEmpty
      ? 0 : WeatherProvider.instance.forecast.map((d) => d.maxC).reduce((a, b) => a > b ? a : b);
  double get _weekLow => WeatherProvider.instance.forecast.isEmpty
      ? 0 : WeatherProvider.instance.forecast.map((d) => d.minC).reduce((a, b) => a < b ? a : b);

  // ─── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    final topColor = _getBackgroundGradient().colors.first;
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: AppBar(
        backgroundColor: topColor,
        elevation: 4, shadowColor: Colors.black87,
        automaticallyImplyLeading: false, centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.4), Colors.transparent],
            ),
          ),
        ),
        leading: GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: CityPickerWidget(
            selectedCity: currentCity,
            onCitySelected: _onCitySelected,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(50)),
                child: const Icon(Icons.account_circle_outlined,
                    color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Offline / no-data banner ──────────────────────────────────────────────
  Widget _buildOfflineBanner({bool noData = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(noData ? Icons.wifi_off : Icons.cloud_off,
              color: Colors.white70, size: 15),
          const SizedBox(width: 6),
          Text(
            noData
                ? 'No internet connection'
                : WeatherProvider.instance.formatLastUpdated(),
            style: const TextStyle(
                color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ─── No-data placeholder body ──────────────────────────────────────────────
  Widget _buildNoDataBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOfflineBanner(noData: true),
          const SizedBox(height: 6),
          // Hero placeholder
          Column(children: [
            const SizedBox(height: 30),
            Icon(Icons.cloud_off, size: 60, color: Colors.white.withOpacity(0.45)),
            const SizedBox(height: 16),
            const Text('--°',
                style: TextStyle(fontSize: 72,
                    fontWeight: FontWeight.w300, color: Colors.white54)),
            const Text('No data available',
                style: TextStyle(fontSize: 26,
                    fontWeight: FontWeight.w300, color: Colors.white54)),
            const SizedBox(height: 8),
            const Text('Feels like --°',
                style: TextStyle(fontSize: 22,
                    fontWeight: FontWeight.w300, color: Colors.white38)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _buildWeekStat(Icons.arrow_upward_rounded, '--°', 'Week High'),
              _buildStatDivider(),
              _buildWeekStat(Icons.arrow_downward_rounded, '--°', 'Week Low'),
            ]),
          ]),
          const SizedBox(height: 20),
          // Placeholder trend card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _cardDecoration(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('TEMPERATURE TREND',
                  style: TextStyle(color: Colors.black54, fontSize: 15,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.wifi_off, size: 40, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    Text('No forecast data',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          // Placeholder forecast table
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: _cardDecoration(),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text('7-DAY FORECAST',
                    style: TextStyle(color: Colors.black54, fontSize: 15,
                        fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ),
              ...List.generate(7, (i) => Column(children: [
                _buildPlaceholderForecastRow(),
                if (i < 6)
                  const Divider(height: 1, thickness: 0.5,
                      indent: 20, endIndent: 20, color: Colors.black12),
              ])),
            ]),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPlaceholderForecastRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        const SizedBox(width: 40,
            child: Text('---', style: TextStyle(
                color: Colors.black38, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(width: 52,
            child: Text('--/--', style: TextStyle(color: Colors.black26, fontSize: 14))),
        const SizedBox(width: 38,
            child: Text('--°', textAlign: TextAlign.right,
                style: TextStyle(color: Colors.black26, fontSize: 15))),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.07),
                borderRadius: BorderRadius.circular(3)),
          ),
        ),
        const SizedBox(width: 8),
        const SizedBox(width: 38,
            child: Text('--°',
                style: TextStyle(color: Colors.black26, fontSize: 15))),
      ]),
    );
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p        = WeatherProvider.instance;
    final weather  = p.weather;
    final forecast = p.forecast;
    final loading  = p.isLoading;
    final isOffline = p.isOffline;
    final noData   = weather == null && isOffline;

    Widget bodyContent;

    if (loading) {
      bodyContent = const Center(
          child: CircularProgressIndicator(color: Colors.white));
    } else if (noData) {
      bodyContent = _buildNoDataBody();
    } else if (weather == null) {
      bodyContent = const Center(
          child: Text('Failed to load weather',
              style: TextStyle(color: Colors.white, fontSize: 24)));
    } else {
      bodyContent = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isOffline) ...[
              _buildOfflineBanner(),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            _buildWeatherHero(weather, forecast),
            const SizedBox(height: 20),
            if (forecast.isNotEmpty) _buildTrendCard(forecast),
            const SizedBox(height: 20),
            if (forecast.isNotEmpty) _buildForecastTable(forecast),
            const SizedBox(height: 80),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const ProfileDrawer(),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      floatingActionButton: AIButton(onPressed: _onAITap),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar:
      BottomNavBar(selectedIndex: _selectedIndex, onTap: _onNavTap),
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: BoxDecoration(gradient: _getBackgroundGradient()),
        child: SafeArea(child: bodyContent),
      ),
    );
  }

  // ─── Weather hero ──────────────────────────────────────────────────────────
  Widget _buildWeatherHero(weather, forecast) {
    return Column(children: [
      const SizedBox(height: 30),
      GradientWeatherIcon(
        icon: weather.iconData,
        size: 60,
        colors: weather.iconGradient,
      ),
      const SizedBox(height: 16),
      Text('${weather.tempC.round()}°',
          style: const TextStyle(
              fontSize: 72, fontWeight: FontWeight.w300, color: Colors.white)),
      Text(weather.condition,
          style: const TextStyle(
              fontSize: 32, fontWeight: FontWeight.w300, color: Colors.white)),
      const SizedBox(height: 8),
      Text('Feels like ${weather.feelsLikeC.round()}°',
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.w300, color: Colors.white)),
      const SizedBox(height: 16),
      if (forecast.isNotEmpty)
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _buildWeekStat(Icons.arrow_upward_rounded,
              '${_weekHigh.round()}°', 'Week High'),
          _buildStatDivider(),
          _buildWeekStat(Icons.arrow_downward_rounded,
              '${_weekLow.round()}°', 'Week Low'),
        ]),
    ]);
  }

  Widget _buildTrendCard(forecast) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TEMPERATURE TREND',
            style: TextStyle(color: Colors.black54, fontSize: 15,
                fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        const SizedBox(height: 16),
        SizedBox(height: 180, child: _TrendChart(days: forecast)),
        const SizedBox(height: 36),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _buildLegendDot(Colors.red.shade400, 'High'),
          const SizedBox(width: 24),
          _buildLegendDot(Colors.blue.shade400, 'Low'),
        ]),
      ]),
    );
  }

  Widget _buildLegendDot(Color color, String label) => Row(children: [
    Container(width: 10, height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 6),
    Text(label, style: const TextStyle(color: Colors.black54, fontSize: 15)),
  ]);

  Widget _buildForecastTable(forecast) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: _cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text('7-DAY FORECAST',
              style: TextStyle(color: Colors.black54, fontSize: 15,
                  fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        ),
        ...List.generate(forecast.length, (i) {
          final isLast = i == forecast.length - 1;
          return Column(children: [
            _buildForecastRow(forecast[i]),
            if (!isLast)
              const Divider(height: 1, thickness: 0.5,
                  indent: 20, endIndent: 20, color: Colors.black12),
          ]);
        }),
      ]),
    );
  }

  Widget _buildForecastRow(day) {
    final double range = _weekHigh - _weekLow == 0 ? 1 : _weekHigh - _weekLow;
    final double startFrac = (day.minC - _weekLow) / range;
    final double widthFrac = (day.maxC - day.minC) / range;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(children: [
        SizedBox(width: 40,
            child: Text(day.day, style: const TextStyle(
                color: Colors.black87, fontSize: 16,
                fontWeight: FontWeight.w600))),
        SizedBox(width: 52,
            child: Text(day.date,
                style: const TextStyle(color: Colors.black45, fontSize: 14))),
        SizedBox(width: 38,
            child: Text('${day.minC.round()}°', textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.blueAccent,
                    fontSize: 15, fontWeight: FontWeight.w500))),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(builder: (context, constraints) {
            final total = constraints.maxWidth;
            return Stack(children: [
              Container(height: 6,
                  decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(3))),
              Positioned(
                left: total * startFrac,
                child: Container(
                  height: 6, width: total * widthFrac.clamp(0.04, 1.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Colors.blue.shade300, Colors.orange.shade400]),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ]);
          }),
        ),
        const SizedBox(width: 8),
        SizedBox(width: 38,
            child: Text('${day.maxC.round()}°',
                style: const TextStyle(color: Colors.deepOrange,
                    fontSize: 15, fontWeight: FontWeight.w500))),
      ]),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white.withOpacity(0.95),
    borderRadius: BorderRadius.circular(20),
    boxShadow: const [
      BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5)
    ],
  );

  Widget _buildWeekStat(IconData icon, String value, String label) =>
      Row(children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(width: 4),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500)),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 17)),
        ]),
      ]);

  Widget _buildStatDivider() => Container(
      height: 36, width: 0.6, color: Colors.white30,
      margin: const EdgeInsets.symmetric(horizontal: 20));
}

// ─── Trend chart ──────────────────────────────────────────────────────────────

class _TrendChart extends StatelessWidget {
  final List days;
  const _TrendChart({required this.days});

  @override
  Widget build(BuildContext context) => Center(
    child: CustomPaint(
      painter: _TrendPainter(days: days),
      child: const SizedBox.expand(),
    ),
  );
}

class _TrendPainter extends CustomPainter {
  final List days;
  _TrendPainter({required this.days});

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    const double padLeft = 10, padRight = 10, padTop = 20, padBottom = 40;
    final double chartW = size.width - padLeft - padRight;
    final double chartH = size.height - padTop - padBottom;

    final allTemps = [...days.map((d) => d.maxC), ...days.map((d) => d.minC)];
    final double minV = allTemps.reduce((a, b) => a < b ? a : b) - 2;
    final double maxV = allTemps.reduce((a, b) => a > b ? a : b) + 2;
    final double valRange = maxV - minV;

    double xOf(int i) =>
        padLeft + 16 + i * (chartW - 32) / (days.length - 1);
    double yOf(double v) =>
        padTop + chartH * (1 - (v - minV) / valRange);

    final gridPaint = Paint()
      ..color = Colors.black.withOpacity(0.07)
      ..strokeWidth = 1;
    for (int i = 0; i < days.length; i++) {
      canvas.drawLine(
          Offset(xOf(i), padTop),
          Offset(xOf(i), padTop + chartH),
          gridPaint);
    }

    final fillPath = Path()..moveTo(xOf(0), yOf(days[0].maxC));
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
              Colors.orange.withOpacity(0.15),
              Colors.blue.withOpacity(0.10),
            ],
          ).createShader(Rect.fromLTWH(padLeft, padTop, chartW, chartH)));

    void drawLine(double Function(dynamic) val, Color color) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(xOf(0), yOf(val(days[0])));
      for (int i = 1; i < days.length; i++) {
        path.lineTo(xOf(i), yOf(val(days[i])));
      }
      canvas.drawPath(path, paint);
    }

    drawLine((d) => d.maxC, Colors.red.shade400);
    drawLine((d) => d.minC, Colors.blue.shade400);

    for (int i = 0; i < days.length; i++) {
      final x  = xOf(i);
      final yH = yOf(days[i].maxC);
      final yL = yOf(days[i].minC);

      for (final (y, c) in [
        (yH, Colors.red.shade400),
        (yL, Colors.blue.shade400),
      ]) {
        canvas.drawCircle(Offset(x, y), 4, Paint()..color = c);
        canvas.drawCircle(Offset(x, y), 2, Paint()..color = Colors.white);
      }

      _drawText(canvas, '${days[i].maxC.round()}°', Offset(x, yH - 28),
          TextStyle(color: Colors.red.shade600, fontSize: 15, fontWeight: FontWeight.bold));
      _drawText(canvas, '${days[i].minC.round()}°', Offset(x, yL + 14),
          TextStyle(color: Colors.blue.shade600, fontSize: 15, fontWeight: FontWeight.bold));
      _drawText(canvas, days[i].day, Offset(x, padTop + chartH + 32),
          const TextStyle(color: Colors.black54, fontSize: 15, fontWeight: FontWeight.w500));
    }
  }

  void _drawText(Canvas canvas, String text, Offset origin, TextStyle style) {
    final tp = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center)
      ..layout(maxWidth: 60);
    tp.paint(canvas, Offset(origin.dx - tp.width / 2, origin.dy));
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.days != days;
}