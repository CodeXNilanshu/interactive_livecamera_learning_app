import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'mission.dart';
import 'app_provider.dart';
import 'mission_provider.dart';
import 'camera_service.dart';
import 'ml_kit_service.dart';
import 'constants.dart';
import 'reward_screen.dart';

enum CameraState {
  idle,
  processing,
  successResult,
  failResult,
  alreadyFound,
}

class CameraScreen extends StatefulWidget {
  final int missionIndex;
  const CameraScreen({super.key, required this.missionIndex});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  CameraState _cameraState = CameraState.idle;
  List<String> _detectedLabels = [];
  String _resultMessage = '';
  String _detectedDisplay = '';
  bool _showFlash = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initCamera();
    MlKitService().initialize();
  }

  Future<void> _initCamera() async {
    final cameraStatus = await Permission.camera.request();
    if (!cameraStatus.isGranted) {
      if (mounted) {
        setState(() => _isCameraInitialized = false);
      }
      return;
    }

    await CameraService.initialize();
    final backCamera = CameraService.backCamera;
    if (backCamera == null) return;

    _cameraController = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController!.initialize();
      if (mounted) {
        setState(() => _isCameraInitialized = true);
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onSnap() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _cameraState == CameraState.processing) {
      return;
    }

    // Flash effect
    setState(() {
      _showFlash = true;
      _cameraState = CameraState.processing;
    });

    await Future.delayed(const Duration(milliseconds: 150));
    setState(() => _showFlash = false);

    try {
      final image = await _cameraController!.takePicture();
      final labels = await MlKitService().labelImage(image.path);

      if (!mounted) return;

      final missionProvider = context.read<MissionProvider>();
      final mission = allMissions[widget.missionIndex];
      final result = missionProvider.processLabels(labels, mission.id);

      setState(() {
        _detectedLabels = labels;
        _detectedDisplay = labels.isNotEmpty ? labels.first : 'something';
      });

      if (result == 'success') {
        final progress = missionProvider.getProgress(mission.id);
        setState(() {
          _cameraState = CameraState.successResult;
          _resultMessage =
              missionProvider.getLastMatchedLabel(labels, mission.id);
        });

        // Check if mission complete
        if (progress.isCompleted) {
          await Future.delayed(const Duration(milliseconds: 1200));
          if (!mounted) return;
          final appProvider = context.read<AppProvider>();
          appProvider.addStars(mission.starsReward);
          appProvider.unlockBadge(mission.id);

          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  RewardScreen(missionIndex: widget.missionIndex),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 600),
            ),
          );
          return;
        }
      } else if (result == 'already_found') {
        setState(() {
          _cameraState = CameraState.alreadyFound;
          _resultMessage = 'Already found! Try something different 🔄';
        });
      } else {
        setState(() {
          _cameraState = CameraState.failResult;
          _resultMessage =
              labels.isNotEmpty ? 'I see a ${labels.first}' : 'nothing clear';
        });
      }

      // Reset after 2 seconds
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _cameraState = CameraState.idle);
      }
    } catch (e) {
      debugPrint('Snap error: $e');
      if (mounted) {
        setState(() => _cameraState = CameraState.idle);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mission = allMissions[widget.missionIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black87,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        'Starting camera... 📷',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Dark vignette overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.3),
                  ],
                ),
              ),
            ),
          ),

          // Flash overlay
          if (_showFlash)
            Positioned.fill(
              child: Container(
                color: Colors.white.withOpacity(0.8),
              ),
            ),

          // Top mission banner
          SafeArea(
            child: Column(
              children: [
                _buildTopBanner(mission),
                const Spacer(),
                if (_cameraState == CameraState.processing)
                  _buildProcessingOverlay(),
                if (_cameraState == CameraState.successResult)
                  _buildResultOverlay(true),
                if (_cameraState == CameraState.failResult)
                  _buildResultOverlay(false),
                if (_cameraState == CameraState.alreadyFound)
                  _buildAlreadyFoundOverlay(),
                const SizedBox(height: 20),
                _buildSnapButton(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBanner(Mission mission) {
    return Consumer<MissionProvider>(
      builder: (context, missionProvider, _) {
        final progress = missionProvider.getProgress(mission.id);
        final remaining = (mission.targetCount - progress.foundCount)
            .clamp(0, mission.targetCount);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 28),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(mission.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Find ${mission.title}',
                              style: GoogleFonts.fredoka(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              remaining > 0
                                  ? '$remaining more to go!'
                                  : '🎉 Mission complete!',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Progress indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${progress.foundCount}/${mission.targetCount}',
                          style: GoogleFonts.fredoka(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF4ECDC4),
            strokeWidth: 4,
          ),
          const SizedBox(height: 16),
          Text(
            'Thinking... 🤔',
            style: GoogleFonts.fredoka(
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Looking at your photo!',
            style: GoogleFonts.nunito(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultOverlay(bool isSuccess) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isSuccess
            ? const Color(0xFF00B894).withOpacity(0.92)
            : const Color(0xFFE17055).withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: (isSuccess ? Colors.green : Colors.orange).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isSuccess ? '✅' : '🔍',
            style: const TextStyle(fontSize: 56),
          ).animate().scale(
                begin: const Offset(0, 0),
                end: const Offset(1, 1),
                duration: const Duration(milliseconds: 400),
                curve: Curves.elasticOut,
              ),
          const SizedBox(height: 12),
          Text(
            isSuccess ? '+1 Found! 🎉' : 'Hmm, try again! 🔍',
            style: GoogleFonts.fredoka(
              fontSize: 26,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isSuccess ? 'Found: $_resultMessage' : '$_resultMessage 🌳',
            style: GoogleFonts.nunito(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0, duration: 300.ms);
  }

  Widget _buildAlreadyFoundOverlay() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF6C5CE7).withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔄', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 8),
          Text(
            'Already found!',
            style: GoogleFonts.fredoka(
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try something different 🌟',
            style: GoogleFonts.nunito(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.2, end: 0, duration: 300.ms);
  }

  Widget _buildSnapButton() {
    return GestureDetector(
      onTap: _cameraState == CameraState.idle ? _onSnap : null,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale:
                _cameraState == CameraState.idle ? _pulseAnimation.value : 1.0,
            child: child,
          );
        },
        child: Container(
          width: 86,
          height: 86,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _cameraState == CameraState.processing
                  ? Colors.grey
                  : AppColors.primary,
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}
