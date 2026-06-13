import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'badge_model.dart';

class BadgeWidget extends StatelessWidget {
  final BadgeModel badge;
  final bool animate;

  const BadgeWidget({super.key, required this.badge, this.animate = false});

  @override
  Widget build(BuildContext context) {
    Widget badgeContent = Container(
      decoration: BoxDecoration(
        gradient: badge.isUnlocked
            ? const LinearGradient(
                colors: [Color(0xFFFFE66D), Color(0xFFFFA552)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFFB2BEC3), Color(0xFF636E72)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: badge.isUnlocked
            ? [
                BoxShadow(
                  color: const Color(0xFFFFE66D).withOpacity(0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Shine effect for unlocked
          if (badge.isUnlocked)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ColorFiltered(
                colorFilter: badge.isUnlocked
                    ? const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.multiply,
                      )
                    : const ColorFilter.matrix([
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
                child: Text(
                  badge.emoji,
                  style: const TextStyle(fontSize: 48),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badge.name,
                textAlign: TextAlign.center,
                style: GoogleFonts.fredoka(
                  fontSize: 15,
                  color: badge.isUnlocked ? Colors.white : Colors.white70,
                ),
              ),
            ],
          ),
          // Lock overlay for locked badges
          if (!badge.isUnlocked)
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🔒', style: TextStyle(fontSize: 20)),
              ),
            ),
        ],
      ),
    );

    if (animate && badge.isUnlocked) {
      return badgeContent
          .animate()
          .scale(
            begin: const Offset(0, 0),
            end: const Offset(1, 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
          )
          .rotate(
            begin: -0.1,
            end: 0,
            duration: const Duration(milliseconds: 600),
          );
    }

    return badgeContent;
  }
}
