import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0, end: -20).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Navigate to home after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const HomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  )),
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53), Color(0xFFFFE66D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Bouncing mascot owl
                AnimatedBuilder(
                  animation: _bounceAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _bounceAnimation.value),
                      child: child,
                    );
                  },
                  child: _buildOwlMascot(),
                ),
                const SizedBox(height: 32),
                // App name
                Text(
                  'Snap Explorer',
                  style: GoogleFonts.fredoka(
                    fontSize: 48,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        offset: const Offset(2, 4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3),
                const SizedBox(height: 12),
                Text(
                  '🔍 Find & Learn! 📷',
                  style: GoogleFonts.nunito(
                    fontSize: 22,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w700,
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
                const SizedBox(height: 48),
                // Loading dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                      )
                          .animate(
                            onPlay: (controller) => controller.repeat(
                              reverse: true,
                            ),
                          )
                          .scaleXY(
                            begin: 0.5,
                            end: 1.0,
                            delay: Duration(milliseconds: i * 200),
                            duration: const Duration(milliseconds: 400),
                          ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOwlMascot() {
    return SizedBox(
      width: 200,
      height: 200,
      child: CustomPaint(
        painter: OwlPainter(),
      ),
    );
  }
}

class OwlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Body
    paint.color = const Color(0xFF8B5E3C);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 20), width: 110, height: 130),
      paint,
    );

    // Belly
    paint.color = const Color(0xFFE8C99A);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 30), width: 70, height: 85),
      paint,
    );

    // Head
    paint.color = const Color(0xFF8B5E3C);
    canvas.drawCircle(Offset(cx, cy - 28), 55, paint);

    // Ear tufts
    paint.color = const Color(0xFF6B4226);
    final earPath = Path();
    // Left ear
    earPath.moveTo(cx - 32, cy - 68);
    earPath.lineTo(cx - 48, cy - 98);
    earPath.lineTo(cx - 18, cy - 78);
    earPath.close();
    // Right ear
    earPath.moveTo(cx + 32, cy - 68);
    earPath.lineTo(cx + 48, cy - 98);
    earPath.lineTo(cx + 18, cy - 78);
    earPath.close();
    canvas.drawPath(earPath, paint);

    // Face circle
    paint.color = const Color(0xFFE8C99A);
    canvas.drawCircle(Offset(cx, cy - 22), 38, paint);

    // Left eye white
    paint.color = Colors.white;
    canvas.drawCircle(Offset(cx - 16, cy - 28), 16, paint);
    // Right eye white
    canvas.drawCircle(Offset(cx + 16, cy - 28), 16, paint);

    // Left eye pupil
    paint.color = const Color(0xFF2D3436);
    canvas.drawCircle(Offset(cx - 14, cy - 28), 9, paint);
    // Right eye pupil
    canvas.drawCircle(Offset(cx + 14, cy - 28), 9, paint);

    // Eye shine
    paint.color = Colors.white;
    canvas.drawCircle(Offset(cx - 10, cy - 32), 3, paint);
    canvas.drawCircle(Offset(cx + 18, cy - 32), 3, paint);

    // Beak
    paint.color = const Color(0xFFE67E22);
    final beakPath = Path();
    beakPath.moveTo(cx - 8, cy - 12);
    beakPath.lineTo(cx, cy - 2);
    beakPath.lineTo(cx + 8, cy - 12);
    beakPath.close();
    canvas.drawPath(beakPath, paint);

    // Wings
    paint.color = const Color(0xFF6B4226);
    // Left wing
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 58, cy + 20), width: 32, height: 70),
      paint,
    );
    // Right wing
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + 58, cy + 20), width: 32, height: 70),
      paint,
    );

    // Camera emoji on belly
    final textPainter = TextPainter(
      text: const TextSpan(text: '📷', style: TextStyle(fontSize: 28)),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(cx - 14, cy + 12));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
