import 'package:flutter/material.dart';
import '../driver/driver_login_page.dart';
import '../navigation_shell.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/bg_welcome.jpeg',
              fit: BoxFit.cover,
            ),
          ),

          // Overlay Content
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Title Header
                  const Column(
                    children: [
                      SizedBox(height: 8),
                      Text(
                        'PAMANA',
                        style: TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          color: Color(0xFF0F382C),
                          shadows: [
                            Shadow(
                              offset: Offset(0, 0),
                              blurRadius: 10.0,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 0),
                      Text(
                        'AI Rural Mobility Coordinator',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E2E27),
                          shadows: [
                            Shadow(
                              offset: Offset(0, 0),
                              blurRadius: 8.0,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Intelligent • Reliable • Accessible',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF0F382C),
                          shadows: [
                            Shadow(
                              offset: Offset(0, 0),
                              blurRadius: 8.0,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Bottom Buttons Block
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F382C),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NavigationShell(),
                              ),
                            );
                          },
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.9),
                            side: const BorderSide(color: Color(0xFFBDC8C3)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DriverLoginPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "I'm a Driver",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2C3E35),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
