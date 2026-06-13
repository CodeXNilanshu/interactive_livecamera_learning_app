import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'badge_model.dart';

class AppProvider extends ChangeNotifier {
  int _totalStars = 0;
  final List<BadgeModel> _badges = List.from(allBadges);

  int get totalStars => _totalStars;
  List<BadgeModel> get badges => _badges;

  AppProvider() {
    loadState();
  }

  void addStars(int count) {
    _totalStars += count;
    notifyListeners();
    _saveState();
  }

  void unlockBadge(String missionId) {
    final idx = _badges.indexWhere((b) => b.missionId == missionId);
    if (idx != -1 && !_badges[idx].isUnlocked) {
      _badges[idx].isUnlocked = true;
      notifyListeners();
      _saveState();
    }
  }

  bool isBadgeUnlocked(String missionId) {
    return _badges.any((b) => b.missionId == missionId && b.isUnlocked);
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_stars', _totalStars);
    final badgeData = _badges.map((b) => jsonEncode(b.toJson())).toList();
    await prefs.setStringList('badges', badgeData);
  }

  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    _totalStars = prefs.getInt('total_stars') ?? 0;
    final badgeData = prefs.getStringList('badges');
    if (badgeData != null) {
      for (int i = 0; i < badgeData.length && i < _badges.length; i++) {
        final saved = BadgeModel.fromJson(jsonDecode(badgeData[i]));
        _badges[i].isUnlocked = saved.isUnlocked;
      }
    }
    notifyListeners();
  }
}
