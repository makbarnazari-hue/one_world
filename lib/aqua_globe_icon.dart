import 'package:flutter/material.dart';

class AquaGlobeIcon extends StatelessWidget {
  final double size;

  const AquaGlobeIcon({super.key, this.size = 95});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Image.asset(
        'file_0000000013c49211b1c0bbf95ae5916e.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}
