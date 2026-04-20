import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../widgets/profile_drawer.dart';

class AwarenessScreen extends StatefulWidget {
  const AwarenessScreen({super.key});

  @override
  State<AwarenessScreen> createState() => _AwarenessScreenState();
}

class _AwarenessScreenState extends State<AwarenessScreen> {
  int _selectedIndex = 3;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static final List<Map<String, String>> sources = [
    {
      'title': 'WHO – Air pollution',
      'url': 'https://www.who.int/health-topics/air-pollution',
    },
    {
      'title': 'WHO – Air quality, energy and health: types of pollutants',
      'url': 'https://www.who.int/teams/environment-climate-change-and-health/air-quality-and-health/health-impacts/types-of-pollutants',
    },
    {
      'title': 'WHO – Global Air Quality Guidelines',
      'url': 'https://www.who.int/publications/i/item/9789240034228',
    },
    {
      'title': 'UNEP – Toxic blaze: the true cost of crop burning',
      'url': 'https://www.unep.org/news-and-stories/story/toxic-blaze-true-cost-crop-burning',
    },
    {
      'title': 'FAO – Producing energy from rice straw: an alternative to burning crop residues',
      'url': 'https://www.fao.org/energy/news-and-events/news/news-details/Producing-energy-from-rice-straw-an-alternative-to-burning-crop-residues-in-India/en',
    },
    {
      'title': 'FAO – Fuel not fire: from burning crop waste to bioenergy',
      'url': 'https://www.fao.org/newsroom/story/Fuel-not-fire-from-burning-crop-waste-to-bioenergy/en',
    },
    {
      'title': 'FAO – Mulching in organic agriculture',
      'url': 'https://www.fao.org/family-farming/detail/en/c/1617795/',
    },
    {
      'title': 'FAO – Composting to improve soil fertility',
      'url': 'https://www.fao.org/family-farming/detail/en/c/1618036/',
    },
    {
      'title': 'FAO – Sustainable bioenergy from agriculture',
      'url': 'https://www.fao.org/energy/areas-of-work/sustainable-bioenergy-from-agriculture/en',
    },
    {
      'title': 'EPA – Research on health effects from air pollution',
      'url': 'https://www.epa.gov/air-research/research-health-effects-air-pollution',
    },
    {
      'title': 'UN Sustainable Development Goals',
      'url': 'https://sdgs.un.org/goals',
    },
    {
      'title': 'UN SDG 3: Good Health and Well-Being',
      'url': 'https://sdgs.un.org/goals/goal3',
    },
    {
      'title': 'UN SDG 11: Sustainable Cities and Communities',
      'url': 'https://sdgs.un.org/goals/goal11',
    },
    {
      'title': 'UN SDG 12: Responsible Consumption and Production',
      'url': 'https://sdgs.un.org/goals/goal12',
    },
    {
      'title': 'UN SDG 13: Climate Action',
      'url': 'https://sdgs.un.org/goals/goal13',
    },
  ];

  late final VideoPlayerController _videoController;
  bool _isVideoReady = false;
  bool _hasStarted   = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _videoController =
        VideoPlayerController.asset('assets/videos/air_pollution.mp4');
    await _videoController.initialize();
    await _videoController.setLooping(false);
    await _videoController.setVolume(1.0);
    // no auto-play
    if (mounted) setState(() => _isVideoReady = true);
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  void _togglePlayPause() {
    if (!_isVideoReady) return;
    setState(() {
      if (_videoController.value.isPlaying) {
        _videoController.pause();
      } else {
        _hasStarted = true;
        _videoController.play();
      }
    });
  }

  void _seekRelative(Duration offset) {
    if (!_isVideoReady) return;

    final current = _videoController.value.position;
    final total = _videoController.value.duration;

    Duration newPos = current + offset;

    if (newPos < Duration.zero) {
      newPos = Duration.zero;
    } else if (newPos > total) {
      newPos = total;
    }

    _videoController.seekTo(newPos);
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/home'); break;
      case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
      case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
      case 3: break;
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
    return const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0xFF064E2A),
        Color(0xFF0A7040),
        Color(0xFF0F9B52),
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
              colors: [
                Colors.black.withOpacity(0.4),
                Colors.transparent,
              ],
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
              Icon(Icons.eco_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Awareness',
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

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: _getBackgroundGradient()),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _HeaderCard(theme: theme),
                    const SizedBox(height: 18),
                    _AwarenessExpansionCard(
                      title: 'What is Air Pollution?',
                      leading: Icons.air,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _InfoParagraph(
                            'Air pollution is the contamination of indoor or outdoor air by chemical, physical, or biological agents that change the natural characteristics of the atmosphere. Major pollutants of public health concern include PM2.5, PM10, carbon monoxide (CO), nitrogen dioxide (NO₂), and ozone (O₃).',
                          ),
                          SizedBox(height: 14),
                          _SectionLabel('Common sources'),
                          SizedBox(height: 10),
                          _BulletList(items: [
                            'Vehicle emissions',
                            'Industrial activities and power generation',
                            'Burning waste and biomass',
                            'Agricultural field burning',
                            'Forest and landscape fires',
                          ]),
                          SizedBox(height: 14),
                          _SectionLabel('Key pollutants'),
                          SizedBox(height: 10),
                          _PollutantGrid(),
                        ],
                      ),
                    ),
                    _AwarenessExpansionCard(
                      title: 'Field Burning and Air Pollution',
                      leading: Icons.local_fire_department_outlined,
                      iconColor: const Color(0xFFFF7A00),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _InfoParagraph(
                            'Field burning is the practice of burning crop residues after harvest to clear land quickly for the next planting cycle. It may be fast and low-cost in the short term, but it releases smoke, particulate matter, toxic gases, and greenhouse gases that can travel far beyond the farm itself.',
                          ),
                          SizedBox(height: 12),
                          _InfoParagraph(
                            'International organizations such as UNEP and FAO note that crop residue burning worsens local air quality and can create regional haze episodes, while also wasting organic material that could instead be reused for compost, mulch, soil improvement, animal feed, or bioenergy in some contexts.',
                          ),
                        ],
                      ),
                    ),
                    _AwarenessExpansionCard(
                      title: 'Impact of Field Burning',
                      leading: Icons.health_and_safety_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _ImpactBlock(
                            title: 'Environmental impact',
                            icon: Icons.eco_outlined,
                            tint: Color(0xFFEAF8EF),
                            items: [
                              'Increases air pollution and smoke haze',
                              'Reduces visibility and affects nearby communities',
                              'Can harm soils, biodiversity, and ecosystems',
                              'Contributes to greenhouse gas emissions and climate change',
                            ],
                          ),
                          SizedBox(height: 12),
                          _ImpactBlock(
                            title: 'Health impact',
                            icon: Icons.favorite_border,
                            tint: Color(0xFFFFF1F2),
                            items: [
                              'Breathing difficulty, coughing, and throat irritation',
                              'Asthma attacks and worsening respiratory disease',
                              'Cardiovascular stress and higher risk for heart and lung disease',
                              'Greater risk for children, older adults, and vulnerable groups',
                            ],
                          ),
                        ],
                      ),
                    ),
                    _AwarenessExpansionCard(
                      title: 'Why Farmers Burn Fields',
                      leading: Icons.agriculture_outlined,
                      child: const _BulletList(items: [
                        'It is fast and easy after harvest',
                        'It removes crop residue quickly',
                        'It may seem less expensive in the short term',
                        'Some farmers have limited access to alternative machinery or services',
                        'There may be little time between harvesting and replanting',
                      ]),
                    ),
                    _AwarenessExpansionCard(
                      title: 'Sustainable Alternatives',
                      leading: Icons.recycling_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _InfoParagraph(
                            'Sustainable residue management can reduce pollution while supporting long-term soil health, farm productivity, and circular use of agricultural materials.',
                          ),
                          SizedBox(height: 14),
                          _AlternativeGrid(),
                        ],
                      ),
                    ),
                    _AwarenessExpansionCard(
                      title: 'What Communities Can Do',
                      leading: Icons.groups_2_outlined,
                      child: const _ActionList(items: [
                        'Avoid burning trash or agricultural waste outdoors',
                        'Support sustainable farming programs and cleaner residue management',
                        'Plant trees and protect green spaces',
                        'Report uncontrolled burning when needed under local rules',
                        'Share awareness about air pollution and health protection',
                      ]),
                    ),
                    _AwarenessExpansionCard(
                      title: 'Why This Matters for the SDGs',
                      leading: Icons.public_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _InfoParagraph(
                            'This feature supports several United Nations Sustainable Development Goals. Cleaner air helps SDG 3 (Good Health and Well-Being), cleaner and safer communities connect with SDG 11 (Sustainable Cities and Communities), responsible waste and residue use supports SDG 12 (Responsible Consumption and Production), and reducing emissions supports SDG 13 (Climate Action).',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    _InlineVideoCard(
                      isReady: _isVideoReady,
                      hasStarted: _hasStarted,
                      controller: _videoController,
                      onTogglePlayPause: _togglePlayPause,
                      onSeek: _seekRelative,
                    ),
                    const SizedBox(height: 16),
                    const _FinalMessageCard(),
                    const SizedBox(height: 16),
                    _SourcesCard(
                      sources: sources,
                      onTap: _openLink,
                    ),
                    const SizedBox(height: 80),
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

// ─── Header card ──────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.16),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.35)),
          ),
          child: const Icon(Icons.eco_outlined, color: Colors.white, size: 42),
        ),
        const SizedBox(height: 14),
        Text(
          'Air Pollution Awareness',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Understanding air pollution and reducing field burning for cleaner air',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 18,
            color: Colors.white.withOpacity(0.95),
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

// ─── Expansion card ───────────────────────────────────────────────────────────

class _AwarenessExpansionCard extends StatelessWidget {
  const _AwarenessExpansionCard({
    required this.title,
    required this.child,
    required this.leading,
    this.iconColor = const Color(0xFF15B55C),
  });

  final String title;
  final Widget child;
  final IconData leading;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.90),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          initiallyExpanded: false,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(leading, color: iconColor),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF48525E),
            ),
          ),
          children: [child],
        ),
      ),
    );
  }
}

// ─── Info paragraph ───────────────────────────────────────────────────────────

class _InfoParagraph extends StatelessWidget {
  const _InfoParagraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        height: 1.7,
        color: Color(0xFF4B5563),
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 15,
        letterSpacing: 0.2,
        color: Color(0xFF475467),
      ),
    );
  }
}

// ─── Bullet list ──────────────────────────────────────────────────────────────

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Icon(Icons.circle,
                    size: 8, color: Color(0xFF16A34A)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: Color(0xFF4B5563),
                  ),
                ),
              ),
            ],
          ),
        ),
      )
          .toList(),
    );
  }
}

// ─── Pollutant grid ───────────────────────────────────────────────────────────

class _PollutantGrid extends StatelessWidget {
  const _PollutantGrid();

  @override
  Widget build(BuildContext context) {
    final pollutants = [
      ('PM2.5', 'Fine particles',      Icons.blur_on_outlined),
      ('PM10',  'Dust particles',      Icons.grain_outlined),
      ('CO',    'Carbon monoxide',     Icons.cloud_outlined),
      ('NO₂',   'Nitrogen dioxide',    Icons.bolt_outlined),
      ('O₃',    'Ground-level ozone',  Icons.wb_sunny_outlined),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: pollutants
          .map(
            (item) => Container(
          width: 150,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.$3,
                    color: const Color(0xFF3B82F6), size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.$1,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF344054))),
                    const SizedBox(height: 2),
                    Text(item.$2,
                        style: const TextStyle(
                            fontSize: 15, color: Color(0xFF667085))),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
          .toList(),
    );
  }
}

// ─── Impact block ─────────────────────────────────────────────────────────────

class _ImpactBlock extends StatelessWidget {
  const _ImpactBlock({
    required this.title,
    required this.icon,
    required this.tint,
    required this.items,
  });

  final String title;
  final IconData icon;
  final Color tint;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF16A34A)),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF344054))),
            ],
          ),
          const SizedBox(height: 10),
          _BulletList(items: items),
        ],
      ),
    );
  }
}

// ─── Alternative grid ─────────────────────────────────────────────────────────

class _AlternativeGrid extends StatelessWidget {
  const _AlternativeGrid();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
      'Composting',
      'Turn crop waste into compost to improve soil fertility.',
      Icons.compost_outlined,
      ),
      (
      'Mulching',
      'Spread residues on the field to retain moisture and reduce erosion.',
      Icons.layers_outlined,
      ),
      (
      'Biomass Use',
      'Use agricultural waste for bioenergy or other productive uses where suitable.',
      Icons.local_fire_department_outlined,
      ),
      (
      'Mechanical Management',
      'Use equipment to chop and mix residues into the soil.',
      Icons.precision_manufacturing_outlined,
      ),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: items
          .map(
            (item) => Container(
          width: 160,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.$3, color: const Color(0xFF16A34A)),
              ),
              const SizedBox(height: 12),
              Text(item.$1,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF344054))),
              const SizedBox(height: 6),
              Text(item.$2,
                  style: const TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Color(0xFF667085))),
            ],
          ),
        ),
      )
          .toList(),
    );
  }
}

// ─── Action list ──────────────────────────────────────────────────────────────

class _ActionList extends StatelessWidget {
  const _ActionList({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (item) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF12B76A),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.check,
                    color: Colors.white, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(item,
                    style: const TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        color: Color(0xFF344054))),
              ),
            ],
          ),
        ),
      )
          .toList(),
    );
  }
}

// ─── Inline video card ────────────────────────────────────────────────────────

class _InlineVideoCard extends StatefulWidget {
  const _InlineVideoCard({
    required this.isReady,
    required this.hasStarted,
    required this.controller,
    required this.onTogglePlayPause,
    required this.onSeek,
  });

  final bool isReady;
  final bool hasStarted;
  final VideoPlayerController controller;
  final VoidCallback onTogglePlayPause;
  final void Function(Duration) onSeek;

  @override
  State<_InlineVideoCard> createState() => _InlineVideoCardState();
}

class _InlineVideoCardState extends State<_InlineVideoCard> {
  late final VoidCallback _listener;

  @override
  void initState() {
    super.initState();
    _listener = () { if (mounted) setState(() {}); };
    widget.controller.addListener(_listener);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_listener);
    super.dispose();
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl      = widget.controller;
    final isPlaying = widget.isReady && ctrl.value.isPlaying;
    final position  = widget.isReady ? ctrl.value.position : Duration.zero;
    final duration  = widget.isReady ? ctrl.value.duration : Duration.zero;
    final progress  = duration.inMilliseconds > 0
        ? (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000),
              blurRadius: 18,
              offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────────
          const Text(
            'Educational Video',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF344054),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'How Field Burning Affects Air Quality',
            style: TextStyle(fontSize: 15, color: Color(0xFF667085)),
          ),
          const SizedBox(height: 14),

          // ── Video viewport ────────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Video frame or loading spinner
                  if (!widget.isReady)
                    const ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                  else
                    VideoPlayer(ctrl),

                  // Pre-play overlay — visible until user first taps play
                  if (widget.isReady && !widget.hasStarted)
                    Container(
                      color: Colors.black.withOpacity(0.45),
                      child: Center(
                        child: GestureDetector(
                          onTap: widget.onTogglePlayPause,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.6),
                                  width: 2),
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ── Progress + controls (shown once ready) ────────────────────────
          if (widget.isReady) ...[
            // Scrub slider
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape:
                const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape:
                const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: const Color(0xFF0F9B52),
                inactiveTrackColor:
                const Color(0xFF0F9B52).withOpacity(0.2),
                thumbColor: const Color(0xFF0F9B52),
                overlayColor:
                const Color(0xFF0F9B52).withOpacity(0.15),
              ),
              child: Slider(
                value: progress,
                onChanged: (v) {
                  final ms = (v * duration.inMilliseconds).round();
                  ctrl.seekTo(Duration(milliseconds: ms));
                },
              ),
            ),

            // Timestamps
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_format(position),
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF667085))),
                  Text(_format(duration),
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF667085))),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Controls row: rewind | play/pause | forward
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ControlButton(
                  icon: Icons.replay_10_rounded,
                  onTap: () =>
                      widget.onSeek(const Duration(seconds: -10)),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: widget.onTogglePlayPause,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0A7040), Color(0xFF0F9B52)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                _ControlButton(
                  icon: Icons.forward_10_rounded,
                  onTap: () =>
                      widget.onSeek(const Duration(seconds: 10)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Control button ───────────────────────────────────────────────────────────

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF0F9B52).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFF0A7040), size: 28),
      ),
    );
  }
}

// ─── Final message card ───────────────────────────────────────────────────────

class _FinalMessageCard extends StatelessWidget {
  const _FinalMessageCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Reducing field burning helps protect air quality, public health, and the environment. By supporting sustainable farming and responsible practices, communities can work together to create cleaner and healthier air for everyone.',
        style: TextStyle(
          fontSize: 15,
          height: 1.65,
          color: Color(0xFF475467),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Sources card ─────────────────────────────────────────────────────────────

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.sources, required this.onTap});

  final List<Map<String, String>> sources;
  final Future<void> Function(String url) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reliable information sources',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF344054),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'These links are suitable for your app documentation, report, or source references.',
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF667085),
            ),
          ),
          const SizedBox(height: 14),
          ...sources.map(
                (source) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => onTap(source['url']!),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.link, color: Color(0xFF16A34A)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          source['title']!,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF344054),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.open_in_new, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}