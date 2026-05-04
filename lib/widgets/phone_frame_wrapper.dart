import 'package:flutter/material.dart';

class PhoneFrameWrapper extends StatelessWidget {
  final Widget child;

  const PhoneFrameWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If screen is small (mobile), use full width
        if (constraints.maxWidth < 600) {
          return child;
        }

        // On large screens, show the centered phone frame
        return Scaffold(
          backgroundColor: const Color(0xFF111111), // Dark background for web page
          body: Center(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 24),
                width: 375, // Max width: 375px (mobile width)
                height: 812, // Standard mobile height
                decoration: BoxDecoration(
                  color: Colors.black, // Outer phone bezel
                  borderRadius: BorderRadius.circular(40), // Outer rounded corners
                  border: Border.all(color: Colors.grey.shade800, width: 2), // Simulate device edges
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 5,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12), // Bezel padding
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white, // Inner screen background
                    borderRadius: BorderRadius.circular(30), // Inner rounded corners
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30), // Clip content properly
                    child: Stack(
                      children: [
                        // App Content
                        Positioned.fill(
                          child: child,
                        ),
                        // Top notch mock
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 120,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(16),
                                  bottomRight: Radius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
