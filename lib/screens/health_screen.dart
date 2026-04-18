import 'package:flutter/material.dart';
import '../models/aqi_model.dart';
import '../services/aqi_service.dart';
import '../services/auth_service.dart';
import '../widgets/ai_button.dart';
import '../widgets/bottom_nav_bar.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  static const String currentCity = 'Phnom Penh';

  final AQIService _aqiService = AQIService();
  final AQIModel _fallbackAqi = AQIModel(
    aqi: 156,
    pm25: 89.0,
    pm10: 124.0,
    no2: 45.0,
    o3: 62.0,
    co: 0.8,
  );
  late final Future<AQIModel> _aqiFuture;

  final Map<String, bool> _sectionsOpen = {
    'guidelines': false,
    'sensitive': false,
    'prevention': false,
  };

  final List<Map<String, dynamic>> _generalGuidelines = const [
    {'text': 'Wear a mask when going outdoors', 'icon': Icons.shield_outlined},
    {'text': 'Limit outdoor activities and exercise', 'icon': Icons.fitness_center_outlined},
    {'text': 'Stay indoors when possible', 'icon': Icons.home_outlined},
    {'text': 'Keep windows and doors closed', 'icon': Icons.close_outlined},
    {'text': 'Use an air purifier if available', 'icon': Icons.air_outlined},
  ];

  final List<Map<String, dynamic>> _sensitiveGroups = const [
    {
      'title': 'Children',
      'icon': Icons.child_care_outlined,
      'advice': 'Avoid prolonged outdoor play and monitor for breathing issues',
    },
    {
      'title': 'Elderly',
      'icon': Icons.groups_outlined,
      'advice': 'Stay indoors and take extra precautions with existing conditions',
    },
    {
      'title': 'Respiratory Conditions',
      'icon': Icons.air_outlined,
      'advice': 'Keep medication nearby and minimize outdoor exposure',
    },
    {
      'title': 'Heart Conditions',
      'icon': Icons.favorite_border,
      'advice': 'Avoid strenuous activities and monitor symptoms closely',
    },
  ];

  final List<Map<String, dynamic>> _preventionTips = const [
    {'text': 'Check AQI levels regularly throughout the day', 'icon': Icons.visibility_outlined},
    {'text': 'Avoid peak pollution hours (early morning, evening)', 'icon': Icons.schedule_outlined},
    {'text': 'Support clean environmental practices', 'icon': Icons.eco_outlined},
    {'text': 'Stay hydrated to help your body cope', 'icon': Icons.water_drop_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _aqiFuture = _aqiService.fetchAQI(currentCity);
  }

  void _toggleSection(String section) {
    setState(() {
      _sectionsOpen[section] = !(_sectionsOpen[section] ?? false);
    });
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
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

  Map<String, dynamic> _getAQIStatus(int aqi) {
    if (aqi <= 50) {
      return {
        'label': 'Good',
        'message': 'Air quality is excellent today',
        'risk': 'Low Risk',
        'riskColor': const Color(0xFF16A34A),
        'gradient': const [Color(0xFF4ADE80), Color(0xFF16A34A)],
        'chipGradient': const [Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
        'textColor': const Color(0xFF15803D),
        'advice': 'Safe for outdoor activities',
      };
    }
    if (aqi <= 100) {
      return {
        'label': 'Moderate',
        'message': 'Air quality is acceptable today',
        'risk': 'Medium Risk',
        'riskColor': const Color(0xFFD97706),
        'gradient': const [Color(0xFFFACC15), Color(0xFFCA8A04)],
        'chipGradient': const [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
        'textColor': const Color(0xFFA16207),
        'advice': 'Limit prolonged outdoor exposure',
      };
    }
    if (aqi <= 150) {
      return {
        'label': 'Unhealthy for Sensitive Groups',
        'message': 'Air quality is concerning for sensitive groups',
        'risk': 'Medium Risk',
        'riskColor': const Color(0xFFEA580C),
        'gradient': const [Color(0xFFFB923C), Color(0xFFEA580C)],
        'chipGradient': const [Color(0xFFFFEDD5), Color(0xFFFDBA74)],
        'textColor': const Color(0xFFEA580C),
        'advice': 'Sensitive groups should reduce outdoor time',
      };
    }
    if (aqi <= 200) {
      return {
        'label': 'Unhealthy',
        'message': 'Air quality is unhealthy today',
        'risk': 'High Risk',
        'riskColor': const Color(0xFFDC2626),
        'gradient': const [Color(0xFFF87171), Color(0xFFDC2626)],
        'chipGradient': const [Color(0xFFFEE2E2), Color(0xFFFCA5A5)],
        'textColor': const Color(0xFFB91C1C),
        'advice': 'Avoid outdoor activities',
      };
    }
    if (aqi <= 300) {
      return {
        'label': 'Very Unhealthy',
        'message': 'Health alert for everyone',
        'risk': 'High Risk',
        'riskColor': const Color(0xFF6B21A8),
        'gradient': const [Color(0xFFA855F7), Color(0xFF6B21A8)],
        'chipGradient': const [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
        'textColor': const Color(0xFF6B21A8),
        'advice': 'Stay indoors as much as possible',
      };
    }
    return {
      'label': 'Hazardous',
      'message': 'Air quality is hazardous today',
      'risk': 'High Risk',
      'riskColor': const Color(0xFF7F1D1D),
      'gradient': const [Color(0xFF9B1C1C), Color(0xFF450A0A)],
      'chipGradient': const [Color(0xFFFEE2E2), Color(0xFFFCA5A5)],
      'textColor': const Color(0xFF7F1D1D),
      'advice': 'Do not go outside under any circumstances',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      floatingActionButton: AIButton(onPressed: _onAITap),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        selectedIndex: 4,
        onTap: _onNavTap,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD180), Color(0xFFFFCC80), Color(0xFFFFF3E0)],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<AQIModel>(
            future: _aqiFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }

              final aqi = snapshot.data ?? _fallbackAqi;
              final status = _getAQIStatus(aqi.aqi);
              final showEmergencyAdvice = aqi.aqi > 150;
              final liveError = snapshot.hasError
                  ? 'Showing cached AQI data. Live AQI is temporarily unavailable.'
                  : null;

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        _HeroHeader(city: currentCity),
                        if (liveError != null) ...[
                          const SizedBox(height: 14),
                          _InfoBanner(message: liveError),
                        ],
                        const SizedBox(height: 18),
                        _AqiSummaryCard(
                          city: currentCity,
                          aqi: aqi,
                          status: status,
                        ),
                        if (showEmergencyAdvice) ...[
                          const SizedBox(height: 14),
                          _EmergencyCard(),
                        ],
                        const SizedBox(height: 14),
                        _SectionCard(
                          title: 'What You Should Do',
                          sectionKey: 'guidelines',
                          isOpen: _sectionsOpen['guidelines'] ?? false,
                          onTap: () => _toggleSection('guidelines'),
                          child: Column(
                            children: _generalGuidelines.map((guideline) {
                              return _ChecklistRow(
                                icon: guideline['icon'] as IconData,
                                text: guideline['text'] as String,
                              );
                            }).toList(),
                          ),
                        ),
                        _SectionCard(
                          title: 'For Sensitive Groups',
                          sectionKey: 'sensitive',
                          isOpen: _sectionsOpen['sensitive'] ?? false,
                          onTap: () => _toggleSection('sensitive'),
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 0.95,
                            children: _sensitiveGroups
                                .map((group) => _SensitiveGroupCard(group: group))
                                .toList(),
                          ),
                        ),
                        _ActivityCard(advice: status['advice'] as String, aqi: aqi.aqi),
                        _SectionCard(
                          title: 'Prevention Tips',
                          sectionKey: 'prevention',
                          isOpen: _sectionsOpen['prevention'] ?? false,
                          onTap: () => _toggleSection('prevention'),
                          child: Column(
                            children: _preventionTips.map((tip) {
                              return _TipRow(
                                icon: tip['icon'] as IconData,
                                text: tip['text'] as String,
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: AppBar(
        backgroundColor: const Color(0xFFFFA726),
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        title: const Text(
          'Health Guidelines',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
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
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.favorite_border, color: Colors.white, size: 72),
        const SizedBox(height: 10),
        const Text(
          'Health',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 52,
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
            fontSize: 20,
            fontWeight: FontWeight.w300,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Guidelines for air quality safety • $city',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ],
    );
  }
}

class _AqiSummaryCard extends StatelessWidget {
  const _AqiSummaryCard({
    required this.city,
    required this.aqi,
    required this.status,
  });

  final String city;
  final AQIModel aqi;
  final Map<String, dynamic> status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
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
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: status['gradient'] as List<Color>,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.wind_power_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 14),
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
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status['message'] as String,
                      style: const TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: status['riskColor'] as Color,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  status['risk'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Badge(icon: Icons.place_outlined, text: city),
              const SizedBox(width: 10),
              _Badge(icon: Icons.shield_outlined, text: status['advice'] as String),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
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
          BoxShadow(color: Colors.black12, blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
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
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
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

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.info_outline, color: Color(0xFFFFA726), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.sectionKey,
    required this.isOpen,
    required this.onTap,
    required this.child,
  });

  final String title;
  final String sectionKey;
  final bool isOpen;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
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
                        fontSize: 14,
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
        children: [
          Container(
            padding: const EdgeInsets.all(10),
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
              style: const TextStyle(fontSize: 14.5, color: Colors.black87),
            ),
          ),
          const Icon(Icons.check_circle_outline, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}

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
            child: Icon(group['icon'] as IconData, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            group['title'] as String,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            group['advice'] as String,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.advice, required this.aqi});

  final String advice;
  final int aqi;

  @override
  Widget build(BuildContext context) {
    final IconData icon = aqi <= 50
        ? Icons.directions_walk_outlined
        : aqi <= 100
            ? Icons.access_time_outlined
            : Icons.home_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 20, spreadRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFFD180), Color(0xFFFFA726)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Activity Advice',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  advice,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
        children: [
          Container(
            padding: const EdgeInsets.all(10),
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
              style: const TextStyle(fontSize: 14.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.black54),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.black54, fontSize: 12.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


