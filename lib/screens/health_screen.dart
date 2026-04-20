import 'package:flutter/material.dart';
import '../models/aqi_model.dart';
import '../providers/weather_provider.dart';
import '../services/auth_service.dart';
import '../widgets/ai_button.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/profile_drawer.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  int _selectedIndex = 4;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final Map<String, bool> _sectionsOpen = {
    'guidelines': false,
    'sensitive':  false,
    'prevention': false,
  };

  final List<Map<String, dynamic>> _generalGuidelines = const [
    {'text': 'Wear a mask when going outdoors',       'icon': Icons.shield_outlined},
    {'text': 'Limit outdoor activities and exercise', 'icon': Icons.fitness_center_outlined},
    {'text': 'Stay indoors when possible',            'icon': Icons.home_outlined},
    {'text': 'Keep windows and doors closed',         'icon': Icons.close_outlined},
    {'text': 'Use an air purifier if available',      'icon': Icons.air_outlined},
  ];

  final List<Map<String, dynamic>> _sensitiveGroups = const [
    {
      'title':  'Children',
      'icon':   Icons.child_care_outlined,
      'advice': 'Avoid prolonged outdoor play and monitor for breathing issues',
    },
    {
      'title':  'Elderly',
      'icon':   Icons.groups_outlined,
      'advice': 'Stay indoors and take extra precautions with existing conditions',
    },
    {
      'title':  'Respiratory Conditions',
      'icon':   Icons.air_outlined,
      'advice': 'Keep medication nearby and minimize outdoor exposure',
    },
    {
      'title':  'Heart Conditions',
      'icon':   Icons.favorite_border,
      'advice': 'Avoid strenuous activities and monitor symptoms closely',
    },
  ];

  final List<Map<String, dynamic>> _preventionTips = const [
    {'text': 'Check AQI levels regularly throughout the day',       'icon': Icons.visibility_outlined},
    {'text': 'Avoid peak pollution hours (early morning, evening)', 'icon': Icons.schedule_outlined},
    {'text': 'Support clean environmental practices',               'icon': Icons.eco_outlined},
    {'text': 'Stay hydrated to help your body cope',                'icon': Icons.water_drop_outlined},
  ];

  @override
  void initState() {
    super.initState();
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

  void _toggleSection(String section) {
    setState(() {
      _sectionsOpen[section] = !(_sectionsOpen[section] ?? false);
    });
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/home'); break;
      case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
      case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
      case 3: Navigator.pushReplacementNamed(context, '/awareness'); break;
      case 4: break;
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
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFFFFB74D), // darker orange
        Color(0xFFFFA726), // medium orange
        Color(0xFFFFE0B2), // slightly warm light
      ],
    );
  }

  // ─── AppBar ────────────────────────────────────────────────────────────────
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
        title: const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite_border, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Health Guidelines',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
            ],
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

  // ─── AQI status map ────────────────────────────────────────────────────────
  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50) {
      return {
        'label':     'Good',
        'message':   'Air quality is excellent today',
        'risk':      'Low Risk',
        'riskColor': const Color(0xFF16A34A),
        'gradient':  const [Color(0xFF4ADE80), Color(0xFF16A34A)],
        'textColor': const Color(0xFF15803D),
        'advice':    'Safe for outdoor activities',
      };
    }
    if (aqi <= 100) {
      return {
        'label':     'Moderate',
        'message':   'Air quality is acceptable today',
        'risk':      'Medium Risk',
        'riskColor': const Color(0xFFD97706),
        'gradient':  const [Color(0xFFFACC15), Color(0xFFCA8A04)],
        'textColor': const Color(0xFFA16207),
        'advice':    'Limit prolonged outdoor exposure',
      };
    }
    if (aqi <= 150) {
      return {
        'label':     'Unhealthy for Sensitive Groups',
        'message':   'Air quality is concerning for sensitive groups',
        'risk':      'Medium Risk',
        'riskColor': const Color(0xFFEA580C),
        'gradient':  const [Color(0xFFFB923C), Color(0xFFEA580C)],
        'textColor': const Color(0xFFEA580C),
        'advice':    'Sensitive groups should reduce outdoor time',
      };
    }
    if (aqi <= 200) {
      return {
        'label':     'Unhealthy',
        'message':   'Air quality is unhealthy today',
        'risk':      'High Risk',
        'riskColor': const Color(0xFFDC2626),
        'gradient':  const [Color(0xFFF87171), Color(0xFFDC2626)],
        'textColor': const Color(0xFFB91C1C),
        'advice':    'Avoid outdoor activities',
      };
    }
    if (aqi <= 300) {
      return {
        'label':     'Very Unhealthy',
        'message':   'Health alert for everyone',
        'risk':      'High Risk',
        'riskColor': const Color(0xFF6B21A8),
        'gradient':  const [Color(0xFFA855F7), Color(0xFF6B21A8)],
        'textColor': const Color(0xFF6B21A8),
        'advice':    'Stay indoors as much as possible',
      };
    }
    return {
      'label':     'Hazardous',
      'message':   'Air quality is hazardous today',
      'risk':      'High Risk',
      'riskColor': const Color(0xFF7F1D1D),
      'gradient':  const [Color(0xFF9B1C1C), Color(0xFF450A0A)],
      'textColor': const Color(0xFF7F1D1D),
      'advice':    'Do not go outside under any circumstances',
    };
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p                   = WeatherProvider.instance;
    final isLoading           = p.isLoading;
    final aqiModel            = p.aqi;
    final aqiValue            = aqiModel?.aqi ?? 0;
    final aqiStatus           = _getAQIStatus(aqiValue);
    final hasAqi              = aqiModel != null;
    final showEmergencyAdvice = hasAqi && aqiValue > 150;
    final isOffline           = p.isOffline;

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: const ProfileDrawer(),
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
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
              child: CircularProgressIndicator(color: Colors.white))
              : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    const _HeroHeader(),
                    const SizedBox(height: 18),

                    // AQI card
                    if (hasAqi) ...[
                      _AqiSummaryCard(
                        aqi: aqiModel!,
                        status: aqiStatus,
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      _AqiUnavailableCard(isOffline: isOffline),
                      const SizedBox(height: 14),
                    ],

                    // Emergency banner
                    if (showEmergencyAdvice) ...[
                      const _EmergencyCard(),
                      const SizedBox(height: 14),
                    ],

                    // What you should do
                    _SectionCard(
                      title: 'WHAT YOU SHOULD DO',
                      isOpen: _sectionsOpen['guidelines'] ?? false,
                      onTap: () => _toggleSection('guidelines'),
                      child: Column(
                        children: _generalGuidelines
                            .map((g) => _ChecklistRow(
                          icon: g['icon'] as IconData,
                          text: g['text'] as String,
                        ))
                            .toList(),
                      ),
                    ),

                    // Sensitive groups
                    _SectionCard(
                      title: 'FOR SENSITIVE GROUPS',
                      isOpen: _sectionsOpen['sensitive'] ?? false,
                      onTap: () => _toggleSection('sensitive'),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cardWidth =
                              (constraints.maxWidth - 12) / 2;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: _sensitiveGroups
                                .map((g) => SizedBox(
                              width: cardWidth,
                              child:
                              _SensitiveGroupCard(group: g),
                            ))
                                .toList(),
                          );
                        },
                      ),
                    ),

                    // Activity advice
                    _ActivityCard(
                      advice: hasAqi
                          ? aqiStatus['advice'] as String
                          : 'AQI data unavailable',
                      aqi: aqiValue,
                      hasData: hasAqi,
                    ),

                    // Prevention tips
                    _SectionCard(
                      title: 'PREVENTION TIPS',
                      isOpen: _sectionsOpen['prevention'] ?? false,
                      onTap: () => _toggleSection('prevention'),
                      child: Column(
                        children: _preventionTips
                            .map((t) => _TipRow(
                          icon: t['icon'] as IconData,
                          text: t['text'] as String,
                        ))
                            .toList(),
                      ),
                    ),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Hero header ──────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.favorite_border, color: Colors.white, size: 72),
        const SizedBox(height: 10),
        const Text(
          'Health Guidelines',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w300,
            color: Colors.white,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Protect Your Health',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 30, fontWeight: FontWeight.w300, color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(
          'Guidelines for air quality safety',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w300,
            color: Colors.white.withOpacity(0.88),
          ),
        ),
      ],
    );
  }
}

// ─── AQI summary card (data available) ───────────────────────────────────────

class _AqiSummaryCard extends StatelessWidget {
  const _AqiSummaryCard({required this.aqi, required this.status});

  final AQIModel aqi;
  final Map<String, dynamic> status;

  @override
  Widget build(BuildContext context) {
    final city = WeatherProvider.instance.currentCity;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT AIR QUALITY',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gradient icon box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: status['gradient'] as List<Color>,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.wind_power_rounded,
                    color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              // AQI number + label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      aqi.aqi.toString(),
                      style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w300,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      status['label'] as String,
                      style: TextStyle(
                        color: status['textColor'] as Color,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      softWrap: true,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status['message'] as String,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 16),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Risk badge — constrained width so it never overflows
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 100),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: status['riskColor'] as Color,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    status['risk'] as String,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Location + advice badges
          Row(
            children: [
              _Badge(icon: Icons.place_outlined, text: city),
              const SizedBox(width: 10),
              _Badge(
                  icon: Icons.shield_outlined,
                  text: status['advice'] as String),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── AQI unavailable card ─────────────────────────────────────────────────────

class _AqiUnavailableCard extends StatelessWidget {
  const _AqiUnavailableCard({required this.isOffline});

  final bool isOffline;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              isOffline ? Icons.wifi_off : Icons.cloud_off,
              color: Colors.grey.shade400,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CURRENT AIR QUALITY',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isOffline
                      ? 'No internet connection — AQI unavailable'
                      : 'AQI data is currently unavailable',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Emergency card ───────────────────────────────────────────────────────────

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12,
              blurRadius: 16,
              offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency Advice',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Seek medical attention if you experience breathing difficulties, chest pain, or severe discomfort. Air quality is at unhealthy levels.',
                  style: TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Expandable section card ──────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.isOpen,
    required this.onTap,
    required this.child,
  });

  final String title;
  final bool isOpen;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 4),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  Icon(
                    isOpen ? Icons.expand_less : Icons.expand_more,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          if (isOpen)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: child,
            ),
        ],
      ),
    );
  }
}

// ─── Checklist row ────────────────────────────────────────────────────────────

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD180), Color(0xFFFFA726)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 20,
            child: Icon(Icons.check_circle_outline,
                color: Colors.grey, size: 20),
          ),
        ],
      ),
    );
  }
}

// ─── Sensitive group card ─────────────────────────────────────────────────────

class _SensitiveGroupCard extends StatelessWidget {
  const _SensitiveGroupCard({required this.group});

  final Map<String, dynamic> group;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD180), Color(0xFFFFA726)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(group['icon'] as IconData,
                color: Colors.white, size: 24),
          ),
          const SizedBox(height: 10),
          Text(
            group['title'] as String,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            group['advice'] as String,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Activity card ────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.advice,
    required this.aqi,
    required this.hasData,
  });

  final String advice;
  final int aqi;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final IconData icon = !hasData
        ? Icons.help_outline
        : aqi <= 50
        ? Icons.directions_walk_outlined
        : aqi <= 100
        ? Icons.access_time_outlined
        : Icons.home_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 4),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: hasData
                    ? const [Color(0xFFFFD180), Color(0xFFFFA726)]
                    : [Colors.grey.shade200, Colors.grey.shade300],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            child: Icon(icon,
                color: hasData ? Colors.white : Colors.grey.shade500,
                size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ACTIVITY ADVICE',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  advice,
                  style: TextStyle(
                    color: hasData ? Colors.black87 : Colors.grey.shade500,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tip row ──────────────────────────────────────────────────────────────────

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Badge ────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 18, color: Colors.black54),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                  height: 1.4,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
          ],
        ),
      ),
    );
  }
}