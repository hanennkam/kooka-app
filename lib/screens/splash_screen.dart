// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'role_select_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _ctrl;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<Offset> _textSlide;
  late Animation<Offset> _btnSlide;
  late Animation<double> _glowOpacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _logoScale = Tween(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.55, curve: Curves.elasticOut)),
    );
    _logoFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.45, curve: Curves.easeIn)),
    );
    _textSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic)),
    );
    _btnSlide = Tween(begin: const Offset(0, 0.35), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 0.9, curve: Curves.easeOutCubic)),
    );
    _glowOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 0.65, curve: Curves.easeInOut)),
    );

    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _navigate() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => const RoleSelectScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.3, -0.2),
            radius: 1.3,
            colors: [
              KookaColors.tealMid,
              KookaColors.teal,
              KookaColors.tealDark,
              Color(0xFF0A3D32),
            ],
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // ── Decorative background circles ──
            Positioned(
              top: -80,
              right: -80,
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, child) => Transform.scale(
                  scale: 0.8 + (_logoScale.value * 0.2),
                  child: child,
                ),
                child: _DecoCircle(size: 260, opacity: 0.06),
              ),
            ),
            Positioned(
              bottom: -40,
              left: -40,
              child: _DecoCircle(size: 200, opacity: 0.05),
            ),
            Positioned(
              top: size.height * 0.18,
              right: -30,
              child: _DecoCircle(size: 110, opacity: 0.07),
            ),
            Positioned(
              bottom: size.height * 0.28,
              left: -55,
              child: _DecoCircle(size: 170, opacity: 0.04),
            ),

            // ── Floating dots pattern ──
            ...List.generate(12, (i) {
              final positions = [
                Offset(size.width * 0.1, size.height * 0.15),
                Offset(size.width * 0.85, size.height * 0.12),
                Offset(size.width * 0.15, size.height * 0.38),
                Offset(size.width * 0.9, size.height * 0.35),
                Offset(size.width * 0.08, size.height * 0.55),
                Offset(size.width * 0.92, size.height * 0.52),
                Offset(size.width * 0.2, size.height * 0.7),
                Offset(size.width * 0.88, size.height * 0.72),
                Offset(size.width * 0.5, size.height * 0.08),
                Offset(size.width * 0.45, size.height * 0.75),
                Offset(size.width * 0.05, size.height * 0.82),
                Offset(size.width * 0.95, size.height * 0.88),
              ];
              return Positioned(
                left: positions[i].dx,
                top: positions[i].dy,
                child: CircleDot(index: i, delay: i * 0.08),
              );
            }),

            // ── Main content ──
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // ── Logo ──
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Soft glow behind logo
                          AnimatedBuilder(
                            animation: _ctrl,
                            builder: (_, child) => Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.15 * _glowOpacity.value),
                                    Colors.white.withOpacity(0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Logo image — no frame, just the image
                          Image.asset(
                            'assets/images/kooka_logo.png',
                            width: 300,
                            height: 300,
                            errorBuilder: (_, __, ___) => Container(
                              width: 300,
                              height: 300,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.15),
                              ),
                              child: Center(
                                child: Text('K',
                                  style: GoogleFonts.poppins(
                                    fontSize: 72,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── App name ──
                  SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: Column(
                        children: [
                          // Title
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Colors.white, Color(0xFFD4F5E9)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: Text(
                              'KOOKA!',
                              style: GoogleFonts.poppins(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -1.5,
                                height: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Tagline
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Learn. Play. Grow.',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.95),
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'by Dev X Media',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.5),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 2),

                  // ── Big START button ──
                  SlideTransition(
                    position: _btnSlide,
                    child: FadeTransition(
                      opacity: _logoFade,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: GestureDetector(
                          onTap: _navigate,
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  KookaColors.orange,
                                  KookaColors.orangeMid,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: KookaColors.orange.withOpacity(0.45),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(30),
                                splashColor: Colors.white.withOpacity(0.2),
                                highlightColor: Colors.white.withOpacity(0.1),
                                onTap: _navigate,
                                child: Center(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'START',
                                        style: GoogleFonts.poppins(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 2.5,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ── Footer ──
                  Text(
                    'BCM3243 · Multimedia Development Workshop',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.35),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _DecoCircle extends StatelessWidget {
  const _DecoCircle({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
        border: Border.all(
          color: Colors.white.withOpacity(opacity * 0.5),
          width: 0.5,
        ),
      ),
    );
  }
}

/// Floating animated dot
class CircleDot extends StatefulWidget {
  const CircleDot({super.key, required this.index, required this.delay});
  final int index;
  final double delay;

  @override
  State<CircleDot> createState() => _CircleDotState();
}

class _CircleDotState extends State<CircleDot> with SingleTickerProviderStateMixin {
  late AnimationController _dotCtrl;
  late Animation<double> _dotAnim;

  @override
  void initState() {
    super.initState();
    _dotCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _dotAnim = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _dotCtrl,
        curve: Interval(widget.delay, widget.delay + 0.6, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  void dispose() {
    _dotCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dotAnim,
      builder: (_, child) => Opacity(
        opacity: 0.2 + (_dotAnim.value * 0.3),
        child: Transform.translate(
          offset: Offset(0, -6 * _dotAnim.value),
          child: Container(
            width: 5 + (widget.index % 3),
            height: 5 + (widget.index % 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }
}