import 'dart:async';
import 'package:flutter/material.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../widgets/profile_drawer.dart';
import '../widgets/city_picker_widget.dart';
import '../widgets/gradient_weather_icon.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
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

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: break;
      case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
      case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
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

  // ─── Gradient ─────────────────────────────────────────────────────────────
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
        colors: [Color(0xFFDA1B60), Color(0xFFFF8A00)],
      );
    } else {
      return const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      );
    }
  }

  // ─── AQI helpers ──────────────────────────────────────────────────────────
  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50)  return {'label': 'Good',                    'color': Colors.green};
    if (aqi <= 100) return {'label': 'Moderate',                'color': Colors.yellow.shade700};
    if (aqi <= 150) return {'label': 'Unhealthy for Sensitive', 'color': Colors.orange.shade600};
    if (aqi <= 200) return {'label': 'Unhealthy',               'color': Colors.red.shade600};
    if (aqi <= 300) return {'label': 'Very Unhealthy',          'color': Colors.deepPurple};
    return           {'label': 'Hazardous',                     'color': const Color(0xFF800000)};
  }

  Map<String, dynamic> _getUVStatus(num uv) {
    if (uv <= 2)  return {'label': 'Low',       'color': Colors.green};
    if (uv <= 5)  return {'label': 'Moderate',  'color': Colors.yellow.shade700};
    if (uv <= 7)  return {'label': 'High',      'color': Colors.orange.shade600};
    if (uv <= 10) return {'label': 'Very High', 'color': Colors.red.shade600};
    return         {'label': 'Extreme',         'color': Colors.deepPurple};
  }

  Map<String, dynamic> _getHumidityStatus(num humidity) {
    if (humidity < 30)  return {'label': 'Dry',         'color': Colors.orange.shade600};
    if (humidity <= 60) return {'label': 'Comfortable', 'color': Colors.green};
    if (humidity <= 80) return {'label': 'Humid',       'color': Colors.yellow.shade700};
    return               {'label': 'Very Humid',        'color': Colors.red.shade600};
  }

  Map<String, dynamic> _getPrecipStatus(double mm) {
    if (mm == 0)  return {'label': 'None',     'color': Colors.grey};
    if (mm < 2.5) return {'label': 'Light',    'color': Colors.lightBlue};
    if (mm < 10)  return {'label': 'Moderate', 'color': Colors.blue};
    if (mm < 50)  return {'label': 'Heavy',    'color': Colors.indigo};
    return         {'label': 'Violent',        'color': Colors.purple};
  }

  Map<String, dynamic> _getWindStatus(num kph) {
    if (kph < 12) return {'label': 'Calm',     'color': Colors.green};
    if (kph < 29) return {'label': 'Breeze',   'color': Colors.lightGreen};
    if (kph < 50) return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (kph < 75) return {'label': 'Strong',   'color': Colors.orange.shade600};
    return         {'label': 'Storm',          'color': Colors.red.shade600};
  }

  Map<String, dynamic> _getVisibilityStatus(num km) {
    if (km >= 10) return {'label': 'Clear',    'color': Colors.green};
    if (km >= 5)  return {'label': 'Good',     'color': Colors.lightGreen};
    if (km >= 2)  return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (km >= 1)  return {'label': 'Poor',     'color': Colors.orange.shade600};
    return         {'label': 'Very Poor',      'color': Colors.red.shade600};
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────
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
        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: CityPickerWidget(
            selectedCity: currentCity,
            onCitySelected: (city) {
              CityProvider.instance.setCity(city);
              WeatherProvider.instance.onCityChanged();
            },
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
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(Icons.account_circle_outlined,
                    color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Offline / no-data banner ─────────────────────────────────────────────
  Widget _buildOfflineBanner({bool noData = false}) {
    final p = WeatherProvider.instance;
    final hasCache = !noData;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasCache ? Icons.cloud_off : Icons.wifi_off,
            color: Colors.white70, size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            hasCache ? p.formatLastUpdated() : 'No internet connection',
            style: const TextStyle(
              color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── No-data placeholder body (offline, no cache) ─────────────────────────
  Widget _buildNoDataBody() {
    final noDataColor = Colors.white.withOpacity(0.4);
    final noDataStyle = TextStyle(
      fontSize: 28, fontWeight: FontWeight.w300, color: noDataColor,
    );
    final badgeStatus = {'label': '--', 'color': Colors.white54};

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOfflineBanner(noData: true),
          const SizedBox(height: 10),
          const SizedBox(height: 36),
          // Hero placeholder
          Column(
            children: [
              Icon(Icons.cloud_off, size: 60, color: Colors.white.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text('--°',
                  style: const TextStyle(
                      fontSize: 72, fontWeight: FontWeight.w300,
                      color: Colors.white54)),
              Text('No data available',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w300,
                      color: Colors.white54)),
              const SizedBox(height: 8),
              Text('Feels like --°',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w300,
                      color: Colors.white38)),
              const SizedBox(height: 10),
              Text('H:--°    L:--°',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w400,
                      color: Colors.white38)),
            ],
          ),
          const SizedBox(height: 26),
          // AQI card placeholder
          _buildPlaceholderCard(
            title: 'CURRENT AIR QUALITY',
            icon: Icons.air,
            value: '--',
            subtitle: 'AQI Index',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDetailCard(
                icon: Icons.wb_sunny_outlined, title: 'UV INDEX',
                value: '--', status: badgeStatus,
              )),
              const SizedBox(width: 16),
              Expanded(child: _buildDetailCard(
                icon: Icons.water_drop_outlined, title: 'HUMIDITY',
                value: '--%', status: badgeStatus,
              )),
            ],
          ),
          const SizedBox(height: 16),
          _buildPlaceholderCard(
            title: 'PRECIPITATION',
            icon: Icons.opacity,
            value: '--',
            subtitle: 'mm  Rainfall',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildDetailCard(
                icon: Icons.air, title: 'WIND SPEED',
                value: '-- km/h', status: badgeStatus,
              )),
              const SizedBox(width: 16),
              Expanded(child: _buildDetailCard(
                icon: Icons.remove_red_eye_outlined, title: 'VISIBILITY',
                value: '-- km', status: badgeStatus,
              )),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard({
    required String title,
    required IconData icon,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.black54, fontSize: 15,
                  fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(icon, size: 40, color: Colors.black26),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 40, fontWeight: FontWeight.w300,
                          color: Colors.black38)),
                  Text(subtitle,
                      style: const TextStyle(
                          color: Colors.black38, fontSize: 15)),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.grey.shade400, width: 1.2),
                ),
                child: const Text('--',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p          = WeatherProvider.instance;
    final weather    = p.weather;
    final isLoading  = p.isLoading;
    final isOffline  = p.isOffline;
    final noData     = weather == null && isOffline; // offline + no cache
    final currentAQI = p.aqi?.aqi ?? 0;
    final aqiStatus  = _getAQIStatus(currentAQI);

    Widget bodyContent;
    if (isLoading) {
      bodyContent = const Center(
          child: CircularProgressIndicator(color: Colors.white));
    } else if (noData) {
      // Offline and no cached data — show placeholder UI
      bodyContent = _buildNoDataBody();
    } else if (weather == null) {
      // Online but failed for another reason
      bodyContent = const Center(
        child: Text('Failed to load weather',
            style: TextStyle(color: Colors.white, fontSize: 24)),
      );
    } else {
      bodyContent = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isOffline) ...[
              _buildOfflineBanner(),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 36),
            Column(
              children: [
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
                const SizedBox(height: 10),
                Text('H:${weather.maxTempC.round()}°    L:${weather.minTempC.round()}°',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w400, color: Colors.white70)),
              ],
            ),
            const SizedBox(height: 26),
            _buildAQICard(aqiStatus, currentAQI),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDetailCard(
                  icon: Icons.wb_sunny_outlined, title: 'UV INDEX',
                  value: weather.uvIndex.toStringAsFixed(1),
                  status: _getUVStatus(weather.uvIndex),
                )),
                const SizedBox(width: 16),
                Expanded(child: _buildDetailCard(
                  icon: Icons.water_drop_outlined, title: 'HUMIDITY',
                  value: '${weather.humidity}%',
                  status: _getHumidityStatus(weather.humidity),
                )),
              ],
            ),
            const SizedBox(height: 16),
            _buildPrecipitationCard(_getPrecipStatus(weather.precipitationMm), weather),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDetailCard(
                  icon: Icons.air, title: 'WIND SPEED',
                  value: '${weather.windKph.round()} km/h',
                  status: _getWindStatus(weather.windKph),
                )),
                const SizedBox(width: 16),
                Expanded(child: _buildDetailCard(
                  icon: Icons.remove_red_eye_outlined, title: 'VISIBILITY',
                  value: '${weather.visibilityKm.round()} km',
                  status: _getVisibilityStatus(weather.visibilityKm),
                )),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const ProfileDrawer(),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(), // ← always visible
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
        child: SafeArea(child: bodyContent),
      ),
    );
  }

  // ─── AQI card ─────────────────────────────────────────────────────────────
  Widget _buildAQICard(Map<String, dynamic> aqiStatus, int currentAQI) {
    final p = WeatherProvider.instance;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Row(
            children: [
              Text('CURRENT AIR QUALITY',
                  style: TextStyle(
                      color: Colors.black54, fontSize: 15,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.air, size: 40, color: Colors.black54),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        p.aqi == null
                            ? const SizedBox(
                          height: 40, width: 40,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : Text(
                          currentAQI.toString(),
                          style: const TextStyle(
                              fontSize: 40, fontWeight: FontWeight.w300),
                        ),
                        const Text('AQI Index',
                            style: TextStyle(color: Colors.black87, fontSize: 15)),
                      ],
                    ),
                  ],
                ),
              ),
              if (p.aqi != null)
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 140),
                      child: _statusBadge(aqiStatus),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Precipitation card ───────────────────────────────────────────────────
  Widget _buildPrecipitationCard(Map<String, dynamic> precipStatus, weather) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Row(
            children: [
              Text('PRECIPITATION',
                  style: TextStyle(
                      color: Colors.black54, fontSize: 15,
                      fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.opacity, size: 40, color: Colors.black54),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: weather.precipitationMm.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w300,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' mm',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Text('Rainfall'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(precipStatus),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Detail card ──────────────────────────────────────────────────────────
  Widget _buildDetailCard({
    required IconData icon, required String title,
    required String value, required Map<String, dynamic> status,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black54, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.black54, fontSize: 13,
                        fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300)),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: double.infinity),
            child: _statusBadge(status, small: true),
          ),
        ],
      ),
    );
  }

  // ─── Shared helpers ───────────────────────────────────────────────────────
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.95),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
      ],
    );
  }

  Widget _statusBadge(Map<String, dynamic> status, {bool small = false}) {
    final color = status['color'] as Color;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 16, vertical: small ? 5 : 8,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 1.2),
      ),
      child: Text(
        status['label'] as String,
        textAlign: TextAlign.center,
        softWrap: true,
        overflow: TextOverflow.visible,
        style: TextStyle(
          color: color,
          fontSize: small ? 13 : 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}