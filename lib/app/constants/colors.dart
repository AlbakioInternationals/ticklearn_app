import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFA7C178);
  static const Color secondary = Color(0xFF716CB2);
  static const Color background = Colors.white;
  static const Color textPrimary = Colors.black;
  static const Color textSecondary = Colors.black45;
  static Color ticklearnAppBar = Colors.grey.shade100;
  static const Color bottomNavigationIcon = Color(0xFFABABAB);
  static const Map<String, Map<String, Color>> subjectsColors = {
    'physics': {'box': Color(0xFFF6ADC9), 'text': Color(0xFFDA6690)},
    'chemistry': {'box': Color(0xFFCAC9E5), 'text': Color(0xFF9898CB)},
    'mathematics': {'box': Color(0xFFA0C8DE), 'text': Color(0xFF759DAF)},
    'biology': {'box': Color(0xFF96CDC8), 'text': Color(0xFF6FB1AA)},
    'others': {'box': Color(0xFFABABAB), 'text': Color(0xFFA7C178)},
  };
  static const Color banner = Color(0xFFD8D8D8);
}
