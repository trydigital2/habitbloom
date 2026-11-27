import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4CAF78);
  static const Color primaryDark = Color(0xFF2E7D55);
  static const Color primaryLight = Color(0xFFA8DDB5);
  static const Color primaryPale = Color(0xFFE6F5EA);
  static const Color background = Color(0xFFF7FAF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF1F7F2);
  static const Color text = Color(0xFF26352C);
  static const Color textMuted = Color(0xFF73857A);
  static const Color accent = Color(0xFFF2C879);
  static const Color accentSoft = Color(0xFFFDF3DF);
  static const Color success = Color(0xFF3FA66D);
  static const Color warning = Color(0xFFE6A23C);
  static const Color error = Color(0xFFD95757);
  static const Color info = Color(0xFF5B9BD5);
  static const Color border = Color(0xFFDDE8DF);
  static const Color darkBackground = Color(0xFF101C15);
  static const Color darkSurface = Color(0xFF18291F);
  static const Color darkSurfaceAlt = Color(0xFF20372A);
  static const Color darkText = Color(0xFFEAF3EC);
  static const Color darkTextMuted = Color(0xFF9FB3A5);
  static const Color darkBorder = Color(0xFF2C4535);

  static const List<Color> habitPalette = <Color>[
    primary,
    accent,
    Color(0xFF7C9EE8),
    Color(0xFFE78C8C),
    Color(0xFF9B8CE8),
    Color(0xFF4FB8C4),
    Color(0xFFE68E5B),
    Color(0xFF8CAE63),
  ];

  static const List<Color> gradient = <Color>[primary, Color(0xFF7BCB96)];

  static Color habitColor(int value) => Color(value);

  static int habitColorValue(Color color) => color.toARGB32();

  static Color byIndex(int index) {
    return habitPalette[index % habitPalette.length];
  }
}
