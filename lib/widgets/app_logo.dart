import 'package:flutter/material.dart';

// logo
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 30,
          decoration: BoxDecoration(
            color: const Color(0xFF6B6B6B),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.play_arrow_rounded,
              color: Colors.white, size: 24),
        ),
        const SizedBox(width: 8),
        const Text(
          'MyCilinder',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1E1E),
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
