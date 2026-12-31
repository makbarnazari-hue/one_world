import 'package:flutter/material.dart';

class AquaGlobeIcon extends StatelessWidget {
  final double size;
  const AquaGlobeIcon({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          radius: 0.9,
          colors: [
            Color(0xFF80D8FF),
            Color(0xFF0091EA),
            Color(0xFF004E9A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0077E6).withValues(alpha: 0.35),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.public,
            size: size * 0.88,
            color: Colors.white.withValues(alpha: 0.92),
          ),
          Positioned(
            top: size * 0.14,
            left: size * 0.2,
            child: Container(
              width: size * 0.25,
              height: size * 0.12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
