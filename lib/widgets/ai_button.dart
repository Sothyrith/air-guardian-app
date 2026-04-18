import 'package:flutter/material.dart';

class AIButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;

  const AIButton({super.key, required this.onPressed, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [
            Color(0xFF9C6BFF), // medium-light purple
            Color(0xFF5A3DCC), // slightly darker but not heavy
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withValues(alpha: 0.25), // softer shadow
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: const Center(
              child: Icon(
                Icons.auto_awesome_outlined,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
