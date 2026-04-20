import 'package:flutter/material.dart';
import '../providers/city_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../widgets/city_picker_widget.dart';
import '../widgets/profile_drawer.dart';

class AQIScreen extends StatefulWidget {
  const AQIScreen({super.key});

  @override
  State<AQIScreen> createState() => _AQIScreenState();
}

class _AQIScreenState extends State<AQIScreen> {
  int _selectedIndex = 1;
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
      case 1: break;
      case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
      case 3: Navigator.pushReplacementNamed(context, '/awareness'); break;
      case 4: Navigator.pushReplacementNamed(context, '/health'); break;
    }
  }

  // ─── AQI status ────────────────────────────────────────────────────────────
  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50) {
      return {
        'label': 'Good',
        'gradientColors': [const Color(0xFF4ADE80), const Color(0xFF16A34A)],
        'healthImpacts': [
          {
            'icon': Icons.check_circle_outline, 'iconColor': Colors.green.shade600,
            'bgColor': Colors.green.shade50,
            'title': 'Air Quality is Satisfactory',
            'subtitle': 'Little or no risk for the general population',
          },
        ],
        'recommendations': [
          {'icon': Icons.wb_sunny_outlined, 'text': 'Enjoy outdoor activities freely'},
          {'icon': Icons.directions_run,    'text': 'Great day for outdoor exercise'},
          {'icon': Icons.window,            'text': 'Open windows for fresh air'},
          {'icon': Icons.people_outline,    'text': 'Safe for all age groups'},
        ],
      };
    } else if (aqi <= 100) {
      return {
        'label': 'Moderate',
        'gradientColors': [const Color(0xFFFACC15), const Color(0xFFCA8A04)],
        'healthImpacts': [
          {
            'icon': Icons.info_outline, 'iconColor': Colors.yellow.shade800,
            'bgColor': Colors.yellow.shade50,
            'title': 'Acceptable Air Quality',
            'subtitle': 'Unusually sensitive people may experience minor symptoms',
          },
        ],
        'recommendations': [
          {'icon': Icons.directions_run,         'text': 'Outdoor exercise is generally fine'},
          {'icon': Icons.health_and_safety,      'text': 'Sensitive individuals take caution'},
          {'icon': Icons.window,                 'text': 'Windows can remain open'},
          {'icon': Icons.monitor_heart_outlined, 'text': 'Monitor symptoms if asthmatic'},
        ],
      };
    } else if (aqi <= 150) {
      return {
        'label': 'Unhealthy for Sensitive',
        'gradientColors': [const Color(0xFFFB923C), const Color(0xFFEA580C)],
        'healthImpacts': [
          {
            'icon': Icons.eco, 'iconColor': Colors.orange.shade700,
            'bgColor': Colors.orange.shade50,
            'title': 'Sensitive Groups at Risk',
            'subtitle': 'Children, elderly, and those with respiratory or heart conditions',
          },
          {
            'icon': Icons.air, 'iconColor': Colors.red.shade400,
            'bgColor': Colors.red.shade50,
            'title': 'Possible Breathing Discomfort',
            'subtitle': 'General public unlikely to be affected at this level',
          },
        ],
        'recommendations': [
          {'icon': Icons.health_and_safety, 'text': 'Sensitive groups limit outdoor time'},
          {'icon': Icons.directions_run,    'text': 'Avoid prolonged outdoor exertion'},
          {'icon': Icons.air,               'text': 'Use air purifier if sensitive'},
          {'icon': Icons.window,            'text': 'Keep windows closed during peak hours'},
        ],
      };
    } else if (aqi <= 200) {
      return {
        'label': 'Unhealthy',
        'gradientColors': [const Color(0xFFF87171), const Color(0xFFDC2626)],
        'healthImpacts': [
          {
            'icon': Icons.eco, 'iconColor': Colors.red.shade600,
            'bgColor': Colors.red.shade50,
            'title': 'Sensitive Groups Seriously at Risk',
            'subtitle': 'Children, elderly, and people with respiratory conditions',
          },
          {
            'icon': Icons.error_outline, 'iconColor': Colors.orange.shade600,
            'bgColor': Colors.orange.shade50,
            'title': 'Everyone May Experience Effects',
            'subtitle': 'Breathing discomfort and reduced lung function possible',
          },
        ],
        'recommendations': [
          {'icon': Icons.masks_outlined, 'text': 'Wear N95 mask outdoors'},
          {'icon': Icons.directions_run, 'text': 'Avoid outdoor exercise'},
          {'icon': Icons.window,         'text': 'Keep windows closed'},
          {'icon': Icons.air,            'text': 'Use air purifier indoors'},
        ],
      };
    } else if (aqi <= 300) {
      return {
        'label': 'Very Unhealthy',
        'gradientColors': [const Color(0xFFA855F7), const Color(0xFF6B21A8)],
        'healthImpacts': [
          {
            'icon': Icons.warning_amber_rounded, 'iconColor': Colors.purple.shade700,
            'bgColor': Colors.purple.shade50,
            'title': 'Health Alert — Everyone at Risk',
            'subtitle': 'Everyone may experience serious health effects',
          },
          {
            'icon': Icons.local_hospital_outlined, 'iconColor': Colors.red.shade700,
            'bgColor': Colors.red.shade50,
            'title': 'Increased Risk of Lung Disease',
            'subtitle': 'Prolonged exposure significantly harmful to lungs and heart',
          },
        ],
        'recommendations': [
          {'icon': Icons.masks_outlined,          'text': 'Wear N95 mask at all times outside'},
          {'icon': Icons.home_outlined,           'text': 'Stay indoors as much as possible'},
          {'icon': Icons.air,                     'text': 'Run air purifier on highest setting'},
          {'icon': Icons.local_hospital_outlined, 'text': 'Seek medical help if symptomatic'},
        ],
      };
    } else {
      return {
        'label': 'Hazardous',
        'gradientColors': [const Color(0xFF9B1C1C), const Color(0xFF450A0A)],
        'healthImpacts': [
          {
            'icon': Icons.dangerous_outlined, 'iconColor': Colors.red.shade900,
            'bgColor': Colors.red.shade50,
            'title': 'Emergency Conditions',
            'subtitle': 'Entire population is likely to be seriously affected',
          },
          {
            'icon': Icons.local_hospital_outlined, 'iconColor': Colors.red.shade700,
            'bgColor': Colors.red.shade100,
            'title': 'Severe Lung & Heart Damage Risk',
            'subtitle': 'Even brief outdoor exposure can cause serious harm',
          },
        ],
        'recommendations': [
          {'icon': Icons.home_outlined,           'text': 'Do NOT go outside under any circumstances'},
          {'icon': Icons.masks_outlined,          'text': 'Wear N95/P100 if you must go out'},
          {'icon': Icons.air,                     'text': 'Seal windows and doors'},
          {'icon': Icons.local_hospital_outlined, 'text': 'Contact emergency services if unwell'},
        ],
      };
    }
  }

  // ─── Default gradient (used when no AQI data) ─────────────────────────────
  static const List<Color> _defaultGradient = [Color(0xFF4ADE80), Color(0xFF16A34A)];

  // ─── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(List<Color> gradientColors) {
    final topColor = gradientColors.first;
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
              colors: [Colors.black.withOpacity(0.2), Colors.transparent],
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

  // ─── Offline banner ────────────────────────────────────────────────────────
  Widget _buildOfflineBanner({bool noData = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(
          noData ? Icons.wifi_off : Icons.cloud_off,
          color: Colors.white70, size: 15,
        ),
        const SizedBox(width: 6),
        Text(
          noData
              ? 'No internet connection'
              : WeatherProvider.instance.formatLastUpdated(),
          style: const TextStyle(
              color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ]),
    );
  }

  // ─── No-data placeholder body ─────────────────────────────────────────────
  Widget _buildNoDataBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildOfflineBanner(noData: true),
          const SizedBox(height: 20),
          // Hero
          Column(children: [
            const Icon(Icons.air, color: Colors.white38, size: 80),
            const SizedBox(height: 4),
            const Text('--',
                style: TextStyle(fontSize: 72,
                    fontWeight: FontWeight.w300, color: Colors.white54)),
            const Text('Air Quality Index',
                style: TextStyle(fontSize: 24,
                    fontWeight: FontWeight.w300, color: Colors.white54)),
            const SizedBox(height: 10),
            const Text('No data available',
                style: TextStyle(fontSize: 22, color: Colors.white38)),
            const SizedBox(height: 20),
            // Scale dots (still informational)
            Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _buildScaleDot(Colors.green,           'Good'),
                _buildScaleLine(),
                _buildScaleDot(Colors.yellow.shade700, 'Moderate'),
                _buildScaleLine(),
                _buildScaleDot(Colors.orange.shade600, 'Sensitive'),
                _buildScaleLine(),
                _buildScaleDot(Colors.red.shade600,    'Unhealthy'),
              ]),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _buildScaleDot(Colors.deepPurple,       'Very Unhealthy'),
                _buildScaleLine(),
                _buildScaleDot(const Color(0xFF800000), 'Hazardous'),
              ]),
            ]),
          ]),
          const SizedBox(height: 20),
          // Placeholder cards
          _buildCard(
            title: 'MAIN POLLUTANTS',
            child: _buildPlaceholderPollutants(),
          ),
          const SizedBox(height: 16),
          _buildCard(
            title: 'HEALTH IMPACT',
            child: _buildPlaceholderRow(
              icon: Icons.info_outline,
              iconColor: Colors.grey.shade400,
              bgColor: Colors.grey.shade50,
              title: 'Data unavailable',
              subtitle: 'Connect to the internet to view health impact',
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            title: 'UNDERSTANDING AQI',
            child: Column(children: [
              _buildAQIRow(color: Colors.green,            label: 'Good',                   range: '0–50',    isLast: false),
              _buildAQIRow(color: Colors.yellow.shade700,  label: 'Moderate',               range: '51–100',  isLast: false),
              _buildAQIRow(color: Colors.orange.shade600,  label: 'Unhealthy for Sensitive', range: '101–150', isLast: false),
              _buildAQIRow(color: Colors.red.shade600,     label: 'Unhealthy',              range: '151–200', isLast: false),
              _buildAQIRow(color: Colors.deepPurple,       label: 'Very Unhealthy',          range: '201–300', isLast: false),
              _buildAQIRow(color: const Color(0xFF800000), label: 'Hazardous',              range: '301–500', isLast: true),
            ]),
          ),
          const SizedBox(height: 90),
        ],
      ),
    );
  }

  Widget _buildPlaceholderPollutants() {
    final names = ['PM2.5', 'PM10', 'CO', 'NO₂', 'O₃'];
    final icons = [
      Icons.trending_up,
      Icons.trending_down,
      Icons.local_fire_department_outlined,
      Icons.warning_amber_rounded,
      Icons.blur_circular_outlined,
    ];
    return Column(children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(3, (i) => _buildPlaceholderPollutantItem(names[i], icons[i])),
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Spacer(),
          ...List.generate(2, (i) => Expanded(
              child: _buildPlaceholderPollutantItem(names[i + 3], icons[i + 3]))),
          const Spacer(),
        ],
      ),
    ]);
  }

  Widget _buildPlaceholderPollutantItem(String name, IconData icon) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [Colors.grey.shade100, Colors.grey.shade200]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 22, color: Colors.black26),
      ),
      Text(name, style: const TextStyle(fontSize: 18, color: Colors.black38)),
      const SizedBox(height: 2),
      const Text('--', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black38)),
      const Text('--', style: TextStyle(fontSize: 18, color: Colors.black38)),
    ]);
  }

  Widget _buildPlaceholderRow({
    required IconData icon, required Color iconColor,
    required Color bgColor, required String title, required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 15, color: Colors.black54)),
          ]),
        ),
      ]),
    );
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p         = WeatherProvider.instance;
    final isLoading = p.isLoading;
    final isOffline = p.isOffline;
    final noData    = p.aqi == null && isOffline; // offline + no cache
    final aqiStatus = p.aqi != null ? _getAQIStatus(p.aqi!.aqi) : null;
    final List<Color> gradientColors = aqiStatus != null
        ? (aqiStatus['gradientColors'] as List).cast<Color>()
        : _defaultGradient;

    Widget bodyContent;

    if (isLoading) {
      bodyContent = const Center(
          child: CircularProgressIndicator(color: Colors.white));
    } else if (noData) {
      // Offline with no cached data — show placeholder UI
      bodyContent = _buildNoDataBody();
    } else if (p.aqi == null) {
      // Online but failed (no cache either)
      bodyContent = const Center(
        child: Text('Failed to load AQI data',
            style: TextStyle(color: Colors.white, fontSize: 20)),
      );
    } else {
      // Normal data display
      final List<Map<String, dynamic>> healthImpacts =
      (aqiStatus!['healthImpacts'] as List).cast<Map<String, dynamic>>();
      final List<Map<String, dynamic>> recommendations =
      (aqiStatus['recommendations'] as List).cast<Map<String, dynamic>>();

      final pollutants = [
        {'name': 'PM2.5', 'value': p.aqi!.pm25.toStringAsFixed(0), 'unit': 'μg/m³', 'icon': Icons.trending_up},
        {'name': 'PM10',  'value': p.aqi!.pm10.toStringAsFixed(0), 'unit': 'μg/m³', 'icon': Icons.trending_down},
        {'name': 'CO',    'value': p.aqi!.co.toStringAsFixed(1),   'unit': 'ppm',    'icon': Icons.local_fire_department_outlined},
        {'name': 'NO₂',   'value': p.aqi!.no2.toStringAsFixed(0),  'unit': 'ppb',    'icon': Icons.warning_amber_rounded},
        {'name': 'O₃',    'value': p.aqi!.o3.toStringAsFixed(0),   'unit': 'ppb',    'icon': Icons.blur_circular_outlined},
      ];

      bodyContent = SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isOffline) ...[_buildOfflineBanner(), const SizedBox(height: 12)],
            Column(children: [
              const Icon(Icons.air, color: Colors.white, size: 80),
              const SizedBox(height: 4),
              Text(p.aqi!.aqi.toString(),
                  style: const TextStyle(fontSize: 72,
                      fontWeight: FontWeight.w300, color: Colors.white)),
              const Text('Air Quality Index',
                  style: TextStyle(fontSize: 24,
                      fontWeight: FontWeight.w300, color: Colors.white)),
              const SizedBox(height: 10),
              Text(aqiStatus['label'] as String,
                  style: const TextStyle(fontSize: 22, color: Colors.white70)),
              const SizedBox(height: 20),
              Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _buildScaleDot(Colors.green,           'Good'),
                  _buildScaleLine(),
                  _buildScaleDot(Colors.yellow.shade700, 'Moderate'),
                  _buildScaleLine(),
                  _buildScaleDot(Colors.orange.shade600, 'Sensitive'),
                  _buildScaleLine(),
                  _buildScaleDot(Colors.red.shade600,    'Unhealthy'),
                ]),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _buildScaleDot(Colors.deepPurple,       'Very Unhealthy'),
                  _buildScaleLine(),
                  _buildScaleDot(const Color(0xFF800000), 'Hazardous'),
                ]),
              ]),
            ]),
            const SizedBox(height: 20),
            _buildCard(
              title: 'MAIN POLLUTANTS',
              child: Column(children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: pollutants.sublist(0, 3)
                      .map((p) => _buildPollutantItem(p))
                      .toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    const Spacer(),
                    ...pollutants.sublist(3)
                        .map((p) => Expanded(child: _buildPollutantItem(p))),
                    const Spacer(),
                  ],
                ),
              ]),
            ),
            const SizedBox(height: 16),
            _buildCard(
              title: 'HEALTH IMPACT',
              child: Column(children: [
                for (int i = 0; i < healthImpacts.length; i++) ...[
                  _buildHealthRow(
                    icon:      healthImpacts[i]['icon']      as IconData,
                    iconColor: healthImpacts[i]['iconColor'] as Color,
                    bgColor:   healthImpacts[i]['bgColor']   as Color,
                    title:     healthImpacts[i]['title']     as String,
                    subtitle:  healthImpacts[i]['subtitle']  as String,
                  ),
                  if (i < healthImpacts.length - 1) const SizedBox(height: 10),
                ],
              ]),
            ),
            const SizedBox(height: 16),
            _buildCard(
              title: 'RECOMMENDATIONS',
              child: Column(children: recommendations.map((rec) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF60A5FA), Color(0xFF2563EB)]),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(rec['icon'] as IconData,
                            color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(rec['text'] as String,
                            style: const TextStyle(
                                fontSize: 15, color: Colors.black87)),
                      ),
                      const Icon(Icons.check_circle_outline,
                          color: Colors.grey, size: 20),
                    ]),
                  ),
                );
              }).toList()),
            ),
            const SizedBox(height: 16),
            _buildCard(
              title: 'UNDERSTANDING AQI',
              child: Column(children: [
                _buildAQIRow(color: Colors.green,            label: 'Good',                   range: '0–50',    isLast: false),
                _buildAQIRow(color: Colors.yellow.shade700,  label: 'Moderate',               range: '51–100',  isLast: false),
                _buildAQIRow(color: Colors.orange.shade600,  label: 'Unhealthy for Sensitive', range: '101–150', isLast: false),
                _buildAQIRow(color: Colors.red.shade600,     label: 'Unhealthy',              range: '151–200', isLast: false),
                _buildAQIRow(color: Colors.deepPurple,       label: 'Very Unhealthy',          range: '201–300', isLast: false),
                _buildAQIRow(color: const Color(0xFF800000), label: 'Hazardous',              range: '301–500', isLast: true),
              ]),
            ),
            const SizedBox(height: 90),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const ProfileDrawer(),
      appBar: _buildAppBar(gradientColors), // ← always visible
      extendBodyBehindAppBar: true,
      floatingActionButton: AIButton(
          onPressed: () => Navigator.pushNamed(context, '/ai-assistant')),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar:
      BottomNavBar(selectedIndex: _selectedIndex, onTap: _onNavTap),
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [
              gradientColors[0],
              gradientColors[1],
              gradientColors[1].withOpacity(0.6),
            ],
          ),
        ),
        child: SafeArea(child: bodyContent),
      ),
    );
  }

  // ─── Reusable widgets ──────────────────────────────────────────────────────
  Widget _buildScaleDot(Color color, String label) => Column(children: [
    Container(width: 14, height: 14,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle,
            border: Border.all(color: Colors.black54, width: 1))),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(fontSize: 16, color: Colors.white70)),
  ]);

  Widget _buildScaleLine() => Container(
      width: 24, height: 1, color: Colors.white70,
      margin: const EdgeInsets.only(bottom: 20));

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 4)
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold,
                color: Colors.black54, letterSpacing: 1.2)),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }

  Widget _buildPollutantItem(Map<String, dynamic> p) => Column(children: [
    Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.grey.shade100, Colors.grey.shade200]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(p['icon'] as IconData, size: 22, color: Colors.black54),
    ),
    Text(p['name'] as String,
        style: const TextStyle(fontSize: 18, color: Colors.black54)),
    const SizedBox(height: 2),
    Text(p['value'] as String,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
    Text(p['unit'] as String,
        style: const TextStyle(fontSize: 18, color: Colors.black54)),
  ]);

  Widget _buildHealthRow({
    required IconData icon, required Color iconColor,
    required Color bgColor, required String title, required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration:
      BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(width: 12),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(fontSize: 15, color: Colors.black54)),
            ])),
      ]),
    );
  }

  Widget _buildAQIRow({
    required Color color, required String label,
    required String range, required bool isLast,
  }) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Container(width: 16, height: 16,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 14),
          Expanded(child: Text(label,
              style: const TextStyle(fontSize: 15, color: Colors.black87))),
          Text(range,
              style: const TextStyle(fontSize: 15, color: Colors.black54)),
        ]),
      ),
      if (!isLast) Divider(height: 1, color: Colors.grey.shade100),
    ]);
  }
}