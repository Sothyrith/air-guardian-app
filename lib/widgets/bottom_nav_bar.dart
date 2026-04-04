import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 5), // 👈 expand upward
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.black54,
          showUnselectedLabels: true,
          iconSize: 26,
          selectedLabelStyle: const TextStyle(fontSize: 15),
          unselectedLabelStyle: const TextStyle(fontSize: 14),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.air), label: 'AQI'),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Forecast'),
            BottomNavigationBarItem(icon: Icon(Icons.info), label: 'Awareness'),
            BottomNavigationBarItem(icon: Icon(Icons.health_and_safety), label: 'Health'),
          ],
        ),
      ),
    );
  }
}