import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'badge_model.dart';
import 'mission.dart';
import 'app_provider.dart';
import 'constants.dart';
import 'badge_widget.dart';

class TrophyScreen extends StatelessWidget {
  const TrophyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Trophies 🏆',
                style: GoogleFonts.fredoka(
                  fontSize: 32,
                  color: AppColors.darkText,
                ),
              ),
              Text(
                'Your amazing achievements!',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: AppColors.darkText.withOpacity(0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        final unlockedCount =
            appProvider.badges.where((b) => b.isUnlocked).length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Stars summary card
              _buildStarsSummary(appProvider.totalStars, unlockedCount),
              const SizedBox(height: 28),

              // Badges grid
              Text(
                'Badges Collection',
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  color: AppColors.darkText,
                ),
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: appProvider.badges.length,
                itemBuilder: (context, index) {
                  final badge = appProvider.badges[index];
                  return Animate(
                    effects: [
                      FadeEffect(
                        delay: Duration(milliseconds: 100 + index * 150),
                        duration: const Duration(milliseconds: 400),
                      ),
                      SlideEffect(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                        delay: Duration(milliseconds: 100 + index * 150),
                        duration: const Duration(milliseconds: 400),
                      ),
                    ],
                    child: BadgeWidget(badge: badge),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Mission progress list
              Text(
                'Mission Progress',
                style: GoogleFonts.fredoka(
                  fontSize: 24,
                  color: AppColors.darkText,
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
              const SizedBox(height: 16),
              ...allMissions.asMap().entries.map(
                    (entry) => _buildMissionProgressTile(
                        context, entry.value, entry.key, appProvider),
                  ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStarsSummary(int totalStars, int unlockedCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE66D), Color(0xFFFFA552)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFE66D).withOpacity(0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Stars',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: totalStars),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOut,
                  builder: (context, value, _) {
                    return Text(
                      '$value ⭐',
                      style: GoogleFonts.fredoka(
                        fontSize: 40,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            width: 2,
            height: 60,
            color: Colors.white.withOpacity(0.3),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Badges Earned',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$unlockedCount / ${allBadges.length} 🏅',
                  style: GoogleFonts.fredoka(
                    fontSize: 36,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1, 1),
          duration: 500.ms,
        );
  }

  Widget _buildMissionProgressTile(
    BuildContext context,
    dynamic mission,
    int index,
    AppProvider appProvider,
  ) {
    final gradient =
        AppColors.missionGradients[index % AppColors.missionGradients.length];
    final isUnlocked = appProvider.isBadgeUnlocked(mission.id);

    return Animate(
      effects: [
        FadeEffect(
          delay: Duration(milliseconds: 500 + index * 100),
          duration: const Duration(milliseconds: 400),
        ),
        SlideEffect(
          begin: const Offset(-0.2, 0),
          end: Offset.zero,
          delay: Duration(milliseconds: 500 + index * 100),
          duration: const Duration(milliseconds: 400),
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              gradient[0].withOpacity(0.15),
              gradient[1].withOpacity(0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: gradient[0].withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(mission.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mission.title,
                    style: GoogleFonts.fredoka(
                      fontSize: 20,
                      color: AppColors.darkText,
                    ),
                  ),
                  Text(
                    isUnlocked ? '✅ Completed!' : 'In progress...',
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      color: isUnlocked
                          ? const Color(0xFF00B894)
                          : AppColors.darkText.withOpacity(0.6),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnlocked)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradient),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 22),
              )
            else
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded,
                    color: Colors.grey, size: 22),
              ),
          ],
        ),
      ),
    );
  }
}
