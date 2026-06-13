import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'badge_model.dart';
import 'mission.dart';
import 'app_provider.dart';
import 'constants.dart';
import 'animated_button.dart';
import 'home_screen.dart';
import 'camera_screen.dart';

class RewardScreen extends StatefulWidget {
  final int missionIndex;
  const RewardScreen({super.key, required this.missionIndex});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _starController;
  late Animation<int> _starCountAnimation;
  bool _showBadge = false;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 4));

    final mission = allMissions[widget.missionIndex];
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _starCountAnimation =
        IntTween(begin: 0, end: mission.starsReward).animate(CurvedAnimation(
      parent: _starController,
      curve: Curves.easeOut,
    ));

    // Trigger animations
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _confettiController.play();
        setState(() => _showBadge = true);
      }
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _starController.forward();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _starController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mission = allMissions[widget.missionIndex];
    final gradient = AppColors.missionGradients[
        widget.missionIndex % AppColors.missionGradients.length];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background decorative circles
            ..._buildDecoCircles(),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // YOU DID IT text
                      Text(
                        'YOU DID IT! 🎉',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.fredoka(
                          fontSize: 52,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              offset: const Offset(2, 4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ).animate().fadeIn(duration: 500.ms).scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1, 1),
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          ),
                      const SizedBox(height: 8),
                      Text(
                        'Mission Complete!',
                        style: GoogleFonts.nunito(
                          fontSize: 22,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w700,
                        ),
                      ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
                      const SizedBox(height: 40),

                      // Badge
                      if (_showBadge) _buildBadge(mission),

                      const SizedBox(height: 32),

                      // Stars earned
                      _buildStarsEarned(),
                      const SizedBox(height: 40),

                      // Buttons
                      _buildButtons(context, mission),
                    ],
                  ),
                ),
              ),
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirection: pi / 2,
                maxBlastForce: 30,
                minBlastForce: 10,
                emissionFrequency: 0.08,
                numberOfParticles: 20,
                gravity: 0.3,
                shouldLoop: false,
                colors: const [
                  Color(0xFFFFE66D),
                  Colors.white,
                  Color(0xFF4ECDC4),
                  Color(0xFFA29BFE),
                  Color(0xFFFF6B6B),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topLeft,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirection: 0,
                maxBlastForce: 25,
                minBlastForce: 8,
                emissionFrequency: 0.05,
                numberOfParticles: 10,
                gravity: 0.25,
                shouldLoop: false,
                colors: const [
                  Color(0xFFFFE66D),
                  Colors.white,
                  Color(0xFF4ECDC4),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirection: pi,
                maxBlastForce: 25,
                minBlastForce: 8,
                emissionFrequency: 0.05,
                numberOfParticles: 10,
                gravity: 0.25,
                shouldLoop: false,
                colors: const [
                  Color(0xFFFFE66D),
                  Colors.white,
                  Color(0xFFA29BFE),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(Mission mission) {
    return Container(
      width: 180,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(mission.emoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 4),
          Text(
            allBadges.firstWhere((b) => b.missionId == mission.id).name,
            textAlign: TextAlign.center,
            style: GoogleFonts.fredoka(
              fontSize: 17,
              color: Colors.white,
            ),
          ),
        ],
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0, 0),
          end: const Offset(1, 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
        )
        .rotate(
          begin: -0.15,
          end: 0,
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
        );
  }

  Widget _buildStarsEarned() {
    return AnimatedBuilder(
      animation: _starCountAnimation,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.25),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('⭐', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Text(
                '+${_starCountAnimation.value} Stars!',
                style: GoogleFonts.fredoka(
                  fontSize: 32,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildButtons(BuildContext context, Mission mission) {
    return Column(
      children: [
        AnimatedButton(
          label: '🏠 HOME',
          onTap: () {
            Navigator.of(context).pushAndRemoveUntil(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const HomeScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              ),
              (route) => false,
            );
          },
          color: Colors.white,
          textColor: AppColors.missionGradients[widget.missionIndex][0],
          fontSize: 22,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () {
            // Find next mission
            final nextIndex = (widget.missionIndex + 1) % allMissions.length;
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    CameraScreen(missionIndex: nextIndex),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
              ),
            );
          },
          child: Text(
            'Next Mission ➡️',
            style: GoogleFonts.nunito(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: Colors.white70,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1000.ms, duration: 500.ms);
  }

  List<Widget> _buildDecoCircles() {
    return [
      Positioned(
        top: -60,
        right: -60,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        bottom: -80,
        left: -40,
        child: Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        top: 200,
        left: -50,
        child: Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            shape: BoxShape.circle,
          ),
        ),
      ),
    ];
  }
}
