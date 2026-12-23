import 'package:flutter/material.dart';

// Colors taken from the CineBox Figma design (dark theme + amber/orange accent)
class AppColors {
  static const Color background = Color(0xFF0E0F14);
  static const Color surface = Color(0xFF181A21);
  static const Color card = Color(0xFF1E2029);
  static const Color border = Color(0xFF2A2D38);

  static const Color primary = Color(0xFFFFB443); // amber
  static const Color primaryDark = Color(0xFFFF7A3D); // orange

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9A9DAA);
  static const Color textDark = Color(0xFF1A1300); // text on amber buttons

  static const Color star = Color(0xFFFFC23D);
  static const Color error = Color(0xFFEF4E4E);
  static const Color success = Color(0xFF3DD68C);

  // Used on buttons, rating badges and the avatar ring
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFC24B), Color(0xFFFF8A3D)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
