
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _glowController;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();

    // Animasi cahaya berdenyut
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Pindah ke halaman utama setelah 4 detik
    _splashTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return const MainScreen();
          },
          transitionDuration: const Duration(milliseconds: 900),
          transitionsBuilder: (
            context,
            animation,
            secondaryAnimation,
            child,
          ) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: child,
              ),
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF252019),
              Color(0xFF121212),
              Color(0xFF080808),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Dekorasi cahaya di background
            Positioned(
              top: 100,
              right: -100,
              child: _buildDecoration(),
            ),
            Positioned(
              bottom: 80,
              left: -100,
              child: _buildDecoration(),
            ),

            // Konten utama
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo dengan efek glow
                  AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      return Container(
                        width: 155,
                        height: 155,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD6AD68),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFD6AD68).withOpacity(
                                0.15 + (_glowController.value * 0.25),
                              ),
                              blurRadius: 20 + (_glowController.value * 20),
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: ClipOval(
                      child: Image.asset(
                        'assets/bear.jfif',
                        width: 145,
                        height: 145,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const ColoredBox(
                            color: Color(0xFF292019),
                            child: Icon(
                              Icons.coffee,
                              color: Color(0xFFD6AD68),
                              size: 75,
                            ),
                          );
                        },
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 900.ms)
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        duration: 1000.ms,
                        curve: Curves.easeOutBack,
                      ),

                  const SizedBox(height: 35),

                  // Nama aplikasi
                  const Text(
                    'TAYARAMA',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 7,
                      color: Color(0xFFD6AD68),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 900.ms)
                      .slideY(
                        begin: 0.5,
                        end: 0,
                        delay: 400.ms,
                        duration: 900.ms,
                        curve: Curves.easeOutCubic,
                      ),

                  const SizedBox(height: 8),

                  const Text(
                    'C O F F E E',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 5,
                      color: Color(0xFFF5F0E8),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 1000.ms),

                  const SizedBox(height: 15),

                  Container(
                    width: 65,
                    height: 1.5,
                    color: const Color(0xFFD6AD68),
                  )
                      .animate()
                      .scaleX(
                        begin: 0,
                        delay: 1000.ms,
                        duration: 700.ms,
                      ),

                  const SizedBox(height: 18),

                  const Text(
                    'A PREMIUM COFFEE EXPERIENCE',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 2,
                      color: Color(0xFFB8B0A4),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 1200.ms),

                ],
              ),
            ),

            // Loading indicator
            Positioned(
              bottom: 65,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  const SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFFD6AD68),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'PREPARING YOUR EXPERIENCE...',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 2,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 1500.ms, duration: 800.ms),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecoration() {
    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            const Color(0xFFD6AD68).withOpacity(0.12),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
