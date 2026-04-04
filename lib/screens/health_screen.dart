import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/ai_button.dart';
import '../services/auth_service.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final int _selectedIndex = 4;

  void _onNavTap(int index) {
    switch (index) {
      case 0: Navigator.pushReplacementNamed(context, '/home'); break;
      case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
      case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
      case 3: Navigator.pushReplacementNamed(context, '/awareness'); break;
      case 4: break; // Already here
    }
  }

  void _onAITap() {
    if (AuthService().isLoggedIn) {
      Navigator.pushNamed(context, '/ai-assistant');
    } else {
      Navigator.pushNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      floatingActionButton: AIButton(onPressed: _onAITap),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBE185D), Color(0xFFF472B6), Color(0xFFFCE7F3)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, color: Colors.white54, size: 64),
                        SizedBox(height: 16),
                        Text(
                          "Health Guidelines",
                          style: TextStyle(fontSize: 22, color: Colors.white70, fontWeight: FontWeight.w300),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "Coming soon...",
                          style: TextStyle(fontSize: 14, color: Colors.white38),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFBE185D),
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text(
        "Health Guidelines",
        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
      ),
      centerTitle: true,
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
              child: const Icon(Icons.account_circle_outlined, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}