import 'dart:ui';
import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex, 
    required this.onFeedTap,
    required this.onMyVideosTap,
  });

  final int currentIndex;
  final VoidCallback onFeedTap;
  final VoidCallback onMyVideosTap;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFFEAE4D9).withValues(alpha: 0.55),
            border: Border(
              top: BorderSide(
                  color: Color(0xFFD9D2C5).withValues(alpha: 0.6)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: onFeedTap,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.home_rounded,
                            color: currentIndex == 0
                                ? Colors.white
                                : const Color(0xFF7A746B),
                            shadows: currentIndex == 0
                                ? const [
                                    Shadow(
                                        color: Color(0x40000000),
                                        blurRadius: 6)
                                  ]
                                : null,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Feed',
                            style: TextStyle(
                              fontSize: 12,
                              color: currentIndex == 0
                                  ? Colors.white
                                  : const Color(0xFF7A746B),
                              fontWeight: currentIndex == 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              shadows: currentIndex == 0
                                  ? const [
                                      Shadow(
                                          color: Color(0x40000000),
                                          blurRadius: 6)
                                    ]
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // botón Mis videos
                  Expanded(
                    child: InkWell(
                      onTap: onMyVideosTap,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            currentIndex == 1
                                ? Icons.video_library
                                : Icons.video_library_outlined,
                            color: currentIndex == 1
                                ? Colors.white
                                : const Color(0xFF7A746B),
                            shadows: currentIndex == 1
                                ? const [
                                    Shadow(
                                        color: Color(0x40000000),
                                        blurRadius: 6)
                                  ]
                                : null,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Mis videos',
                            style: TextStyle(
                              fontSize: 12,
                              color: currentIndex == 1
                                  ? Colors.white
                                  : const Color(0xFF7A746B),
                              fontWeight: currentIndex == 1
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              shadows: currentIndex == 1
                                  ? const [
                                      Shadow(
                                          color: Color(0x40000000),
                                          blurRadius: 6)
                                    ]
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
