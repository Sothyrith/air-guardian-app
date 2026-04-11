import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../widgets/profile_drawer.dart';
import '../widgets/city_picker_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  Weather? weather;
  bool isLoading = true;
  bool isOffline = false;
  DateTime? lastUpdated;
  String currentCity = 'Phnom Penh';
  int _selectedIndex = 0;
  Timer? _timer;

  final int currentAQI = 156;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // ─── Cache keys ───────────────────────────────────────────────────────────
  String get _cacheKey => 'weather_cache_$currentCity';
  static const String _cacheTimeKey = 'weather_cache_time_';

  @override
  void initState() {
    super.initState();
    fetchWeather();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) => fetchWeather());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ─── Cache helpers ────────────────────────────────────────────────────────
  Future<void> _saveCache(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(data));
    await prefs.setString(
      '$_cacheTimeKey$currentCity',
      DateTime.now().toIso8601String(),
    );
  }

  Future<Map<String, dynamic>?> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    final timeRaw = prefs.getString('$_cacheTimeKey$currentCity');
    if (raw == null) return null;
    final time = timeRaw != null ? DateTime.tryParse(timeRaw) : null;
    if (time != null) lastUpdated = time;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  String _formatLastUpdated() {
    if (lastUpdated == null) return 'Cached data';
    final diff = DateTime.now().difference(lastUpdated!);
    if (diff.inMinutes < 60) return 'Last updated ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Last updated ${diff.inHours}h ago';
    return 'Last updated ${diff.inDays}d ago';
  }

  // ─── Fetch weather ────────────────────────────────────────────────────────
  Future<void> fetchWeather() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final data = await _weatherService.fetchWeather(currentCity);
      if (!mounted) return;

      // Persist to cache (assumes Weather has a toJson() method)
      try {
        await _saveCache(data.toJson());
      } catch (_) {}

      setState(() {
        weather = data;
        isLoading = false;
        isOffline = false;
        lastUpdated = DateTime.now();
      });
    } catch (e) {
      debugPrint('Weather fetch error: $e');
      if (!mounted) return;

      // Try cache
      final cached = await _loadCache();
      if (cached != null) {
        try {
          setState(() {
            weather = Weather.fromJson(cached);
            isLoading = false;
            isOffline = true;
          });
          return;
        } catch (_) {}
      }

      setState(() {
        isLoading = false;
        isOffline = true;
      });
    }
  }

  // ─── Navigation ───────────────────────────────────────────────────────────
  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/aqi');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/forecast');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/awareness');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/health');
        break;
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
        colors: [Color(0xFFDA1B60), Color(0xFFFF8A00)],
      );
    } else {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
      );
    }
  }

  // ─── AQI helpers ──────────────────────────────────────────────────────────
  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50) return {'label': 'Good', 'color': Colors.green};
    if (aqi <= 100) return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (aqi <= 150) return {'label': 'Unhealthy for Sensitive', 'color': Colors.orange};
    if (aqi <= 200) return {'label': 'Unhealthy', 'color': Colors.red};
    if (aqi <= 300) return {'label': 'Very Unhealthy', 'color': Colors.purple};
    return {'label': 'Hazardous', 'color': const Color(0xFF7E0023)};
  }

  // ─── UV condition ─────────────────────────────────────────────────────────
  Map<String, dynamic> _getUVStatus(num uv) {
    if (uv <= 2) return {'label': 'Low', 'color': Colors.green};
    if (uv <= 5) return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (uv <= 7) return {'label': 'High', 'color': Colors.orange};
    if (uv <= 10) return {'label': 'Very High', 'color': Colors.red};
    return {'label': 'Extreme', 'color': Colors.purple};
  }

  // ─── Humidity condition ───────────────────────────────────────────────────
  Map<String, dynamic> _getHumidityStatus(num humidity) {
    if (humidity < 30) return {'label': 'Dry', 'color': Colors.orange};
    if (humidity <= 60) return {'label': 'Comfortable', 'color': Colors.green};
    if (humidity <= 80) return {'label': 'Humid', 'color': Colors.yellow.shade700};
    return {'label': 'Very Humid', 'color': Colors.red};
  }

  // ─── Precipitation condition ──────────────────────────────────────────────
  Map<String, dynamic> _getPrecipStatus(double mm) {
    if (mm == 0) return {'label': 'None', 'color': Colors.grey};
    if (mm < 2.5) return {'label': 'Light', 'color': Colors.lightBlue};
    if (mm < 10) return {'label': 'Moderate', 'color': Colors.blue};
    if (mm < 50) return {'label': 'Heavy', 'color': Colors.indigo};
    return {'label': 'Violent', 'color': Colors.purple};
  }

  // ─── Wind condition ───────────────────────────────────────────────────────
  Map<String, dynamic> _getWindStatus(num kph) {
    if (kph < 12) return {'label': 'Calm', 'color': Colors.green};
    if (kph < 29) return {'label': 'Breeze', 'color': Colors.lightGreen};
    if (kph < 50) return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (kph < 75) return {'label': 'Strong', 'color': Colors.orange};
    return {'label': 'Storm', 'color': Colors.red};
  }

  // ─── Visibility condition ─────────────────────────────────────────────────
  Map<String, dynamic> _getVisibilityStatus(num km) {
    if (km >= 10) return {'label': 'Clear', 'color': Colors.green};
    if (km >= 5) return {'label': 'Good', 'color': Colors.lightGreen};
    if (km >= 2) return {'label': 'Moderate', 'color': Colors.yellow.shade700};
    if (km >= 1) return {'label': 'Poor', 'color': Colors.orange};
    return {'label': 'Very Poor', 'color': Colors.red};
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────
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
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.4), Colors.transparent],
            ),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: CityPickerWidget(
            selectedCity: currentCity,
            onCitySelected: (city) {
              setState(() => currentCity = city);
              fetchWeather();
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

  // ─── Offline banner ───────────────────────────────────────────────────────
  Widget _buildOfflineBanner() {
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
          const Icon(Icons.cloud_off, color: Colors.white70, size: 15),
          const SizedBox(width: 6),
          Text(
            _formatLastUpdated(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final aqiStatus = _getAQIStatus(currentAQI);

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const ProfileDrawer(),
      extendBodyBehindAppBar: true,
      appBar: isLoading ? null : _buildAppBar(),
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
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(color: Colors.white),
          )
              : weather == null
              ? const Center(
            child: Text(
              'Failed to load weather',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Offline banner ─────────────────────────────
                if (isOffline) ...[
                  _buildOfflineBanner(),
                  const SizedBox(height: 10),
                ],

                // ── Weather hero ───────────────────────────────
                const SizedBox(height: 6),
                Column(
                  children: [
                    Icon(weather!.iconData, size: 60, color: Colors.white),
                    const SizedBox(height: 5),
                    Text(
                      '${weather!.tempC.round()}°C',
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      weather!.condition,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Feels like ${weather!.feelsLikeC.round()}°C',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'H:${weather!.maxTempC.round()}°  L:${weather!.minTempC.round()}°',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w400,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // ── 1. AQI card ────────────────────────────────
                _buildAQICard(aqiStatus),
                const SizedBox(height: 16),

                // ── 2. UV + Humidity row ───────────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.wb_sunny_outlined,
                        title: 'UV INDEX',
                        value: weather!.uvIndex.toStringAsFixed(1),
                        status: _getUVStatus(weather!.uvIndex),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.water_drop_outlined,
                        title: 'HUMIDITY',
                        value: '${weather!.humidity}%',
                        status: _getHumidityStatus(weather!.humidity),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── 3. Precipitation card ──────────────────────
                _buildPrecipitationCard(
                  _getPrecipStatus(weather!.precipitationMm),
                ),
                const SizedBox(height: 16),

                // ── 4. Wind + Visibility row ───────────────────
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.air,
                        title: 'WIND SPEED',
                        value: '${weather!.windKph.round()} km/h',
                        status: _getWindStatus(weather!.windKph),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.remove_red_eye_outlined,
                        title: 'VISIBILITY',
                        value: '${weather!.visibilityKm.round()} km',
                        status: _getVisibilityStatus(weather!.visibilityKm),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── AQI card ─────────────────────────────────────────────────────────────
  Widget _buildAQICard(Map<String, dynamic> aqiStatus) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Row(
            children: [
              Text(
                'CURRENT AIR QUALITY',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.air, size: 40, color: Colors.black54),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentAQI.toString(),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const Text(
                        'AQI Index',
                        style: TextStyle(color: Colors.black87, fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
              _statusBadge(aqiStatus),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Precipitation card ───────────────────────────────────────────────────
  Widget _buildPrecipitationCard(Map<String, dynamic> precipStatus) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Row(
            children: [
              Text(
                'PRECIPITATION',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Water droplet icon
                  const Icon(Icons.opacity, size: 40, color: Colors.black54),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Value with mm inline
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            weather!.precipitationMm.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'mm',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w400,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Rainfall',
                        style: TextStyle(color: Colors.black87, fontSize: 15),
                      ),
                    ],
                  ),
                ],
              ),
              _statusBadge(precipStatus),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Detail card (UV / Humidity / Wind / Visibility) ──────────────────────
  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required Map<String, dynamic> status,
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
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 6),
          _statusBadge(status, small: true),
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
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 10 : 16,
        vertical: small ? 5 : 8,
      ),
      decoration: BoxDecoration(
        color: (status['color'] as Color).withOpacity(0.15),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: status['color'] as Color,
          width: 1.2,
        ),
      ),
      child: Text(
        status['label'] as String,
        style: TextStyle(
          color: status['color'] as Color,
          fontSize: small ? 13 : 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}