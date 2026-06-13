import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'mission.dart';

class MissionProgress {
  final String missionId;
  int foundCount;
  List<String> capturedLabels;
  bool isCompleted;

  MissionProgress({
    required this.missionId,
    this.foundCount = 0,
    List<String>? capturedLabels,
    this.isCompleted = false,
  }) : capturedLabels = capturedLabels ?? [];

  Map<String, dynamic> toJson() => {
        'missionId': missionId,
        'foundCount': foundCount,
        'capturedLabels': capturedLabels,
        'isCompleted': isCompleted,
      };

  factory MissionProgress.fromJson(Map<String, dynamic> json) =>
      MissionProgress(
        missionId: json['missionId'],
        foundCount: json['foundCount'] ?? 0,
        capturedLabels: List<String>.from(json['capturedLabels'] ?? []),
        isCompleted: json['isCompleted'] ?? false,
      );
}

class MissionProvider extends ChangeNotifier {
  final Map<String, MissionProgress> _progressMap = {};
  int _currentMissionIndex = 0;

  int get currentMissionIndex => _currentMissionIndex;
  Mission get currentMission => allMissions[_currentMissionIndex];

  MissionProvider() {
    _initProgress();
  }

  void _initProgress() {
    for (final mission in allMissions) {
      _progressMap[mission.id] = MissionProgress(missionId: mission.id);
    }
  }

  MissionProgress getProgress(String missionId) {
    return _progressMap[missionId] ?? MissionProgress(missionId: missionId);
  }

  void setCurrentMission(int index) {
    _currentMissionIndex = index;
    notifyListeners();
  }

  /// Returns: 'success', 'already_found', 'no_match'
  String processLabels(List<String> detectedLabels, String missionId) {
    final mission = allMissions.firstWhere((m) => m.id == missionId);
    final progress = _progressMap[missionId]!;

    String? matchedLabel;
    for (final detected in detectedLabels) {
      final lower = detected.toLowerCase();
      for (final target in mission.targetLabels) {
        if (lower.contains(target) || target.contains(lower)) {
          matchedLabel = detected;
          break;
        }
      }
      if (matchedLabel != null) break;
    }

    if (matchedLabel == null) return 'no_match';

    // Check if already captured
    final alreadyCaptured = progress.capturedLabels.any((label) {
      final lLabel = label.toLowerCase();
      final lMatched = matchedLabel!.toLowerCase();
      return lLabel.contains(lMatched) || lMatched.contains(lLabel);
    });

    if (alreadyCaptured) return 'already_found';

    // Success!
    progress.capturedLabels.add(matchedLabel);
    progress.foundCount++;

    if (progress.foundCount >= mission.targetCount) {
      progress.isCompleted = true;
    }

    notifyListeners();
    _saveProgress();
    return 'success';
  }

  String getLastMatchedLabel(List<String> detectedLabels, String missionId) {
    final mission = allMissions.firstWhere((m) => m.id == missionId);
    for (final detected in detectedLabels) {
      final lower = detected.toLowerCase();
      for (final target in mission.targetLabels) {
        if (lower.contains(target) || target.contains(lower)) {
          return detected;
        }
      }
    }
    return detectedLabels.isNotEmpty ? detectedLabels.first : 'something';
  }

  void resetMission(String missionId) {
    _progressMap[missionId] = MissionProgress(missionId: missionId);
    notifyListeners();
    _saveProgress();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _progressMap.map(
      (key, value) => MapEntry(key, jsonEncode(value.toJson())),
    );
    await prefs.setString('mission_progress', jsonEncode(data));
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mission_progress');
    if (raw != null) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in data.entries) {
        _progressMap[entry.key] =
            MissionProgress.fromJson(jsonDecode(entry.value));
      }
      notifyListeners();
    }
  }
}
