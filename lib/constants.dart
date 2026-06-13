import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFFF6B6B);
  static const Color secondary = Color(0xFF4ECDC4);
  static const Color accent = Color(0xFFFFE66D);
  static const Color purple = Color(0xFFA29BFE);
  static const Color background = Color(0xFFFFF9F0);
  static const Color darkText = Color(0xFF2D3436);
  static const Color cardGreen = Color(0xFF55EFC4);
  static const Color cardOrange = Color(0xFFFFAB76);
  static const Color white = Colors.white;

  static const List<List<Color>> missionGradients = [
    [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
    [Color(0xFF4ECDC4), Color(0xFF44A08D)],
    [Color(0xFFFFE66D), Color(0xFFFFA552)],
  ];
}

class AppStrings {
  static const String appName = 'Snap Explorer';
  static const String greeting = 'Hi Explorer! 👋';
  static const String totalStars = 'Total Stars';
}
