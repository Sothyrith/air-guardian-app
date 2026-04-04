import 'dart:async';
import 'package:flutter/material.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();
  Weather? weather;
  bool isLoading = true;
  String currentCity = "Bali  ";
  int _selectedIndex = 0;
  Timer? _timer;

  final int currentAQI = 156;

  @override
  void initState() {
    super.initState();
    fetchWeather();
    _timer = Timer.periodic(const Duration(minutes: 30), (_) {
      fetchWeather();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchWeather() async {
    try {
      final data = await _weatherService.fetchWeather(currentCity);
      if (mounted) {
        setState(() {
          weather = data;
          isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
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

  LinearGradient _getBackgroundGradient() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF2C7A7B),
          Color(0xFF5A67D8),
          Color(0xFF1A5276),
        ],
      );
    } else if (hour >= 12 && hour < 17) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.0, 0.5, 1.0],
        colors: [
          Color(0xFF1E3A8A),
          Color(0xFF3B82F6),
          Color(0xFFDBEAFE),
        ],
      );
    } else if (hour >= 17 && hour < 20) {
      return const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0xFFda1b60),
          Color(0xFFff8a00),
        ],
      );
    } else {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0F2027),
          Color(0xFF203A43),
          Color(0xFF2C5364),
        ],
      );
    }
  }

  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50) return {"label": "Good", "color": Colors.green};
    if (aqi <= 100) return {"label": "Moderate", "color": Colors.yellow.shade700};
    if (aqi <= 150) return {"label": "Unhealthy for Sensitive", "color": Colors.orange};
    return {"label": "Unhealthy", "color": Colors.red};
  }

  PreferredSizeWidget _buildAppBar() {
    final topColor = _getBackgroundGradient().colors.first;

    return AppBar(
      backgroundColor: topColor,
      elevation: 4,
      shadowColor: Colors.black87,
      automaticallyImplyLeading: false,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.4), // ← adjust 0.3 to make darker/lighter
              Colors.transparent,
            ],
          ),
        ),
      ),
      title: Row(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final aqiStatus = _getAQIStatus(currentAQI);

    return Scaffold(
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
        decoration: BoxDecoration(
          gradient: _getBackgroundGradient(),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(color: Colors.white),
          )
              : weather == null
              ? const Center(
            child: Text(
              "Failed to load weather",
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 6),
                // Main Weather Display
                Column(
                  children: [
                    Image.network(
                      weather!.iconUrl,
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "${weather!.tempC.round()}°",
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
                      "Feels like ${weather!.feelsLikeC.round()}°",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Weather Stats Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildMiniStat(Icons.water_drop_outlined, "${weather!.humidity}%"),
                        _buildDivider(),
                        _buildMiniStat(Icons.air, "${weather!.windKph.round()} km/h"),
                        _buildDivider(),
                        _buildMiniStat(Icons.remove_red_eye_outlined, "${weather!.visibilityKm.round()} km"),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Current AQI Status Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "CURRENT AIR QUALITY",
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
                                    "AQI Index",
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: aqiStatus["color"],
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Text(
                              aqiStatus["label"],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // UV Index & Humidity Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.speed,
                        title: "UV INDEX",
                        value: weather!.uvIndex.toString(),
                        subtitle: weather!.uvIndex > 7 ? "Very High" : "Moderate",
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDetailCard(
                        icon: Icons.water_drop_outlined,
                        title: "HUMIDITY",
                        value: "${weather!.humidity}%",
                        subtitle: "Moderate",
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

  Widget _buildMiniStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 19),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w500,
          ),
        ),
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

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.black54, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w300),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.black87, fontSize: 15),
          ),
        ],
      ),
    );
  }
}