import 'package:flutter/material.dart';

class AppColors {
  static const Color bgPrimary = Color(0xFF050816);
  static const Color bgSecondary = Color(0xFF111827);
  
  static Color glassOverlay({double opacity = 0.08}) => 
      Colors.white.withOpacity(opacity);

  static const Color xPrimary = Color(0xFF22D3EE);
  static const Color xGlow = Color(0xFF38BDF8);
  
  static const Color oPrimary = Color(0xFFF472D0);
  static const Color oGlow = Color(0xFFFB37FF);

  static const Color winAccent = Color(0xFF22C55E);
  static const Color drawAccent = Color(0xFFFACC15);
  static const Color errorAccent = Color(0xFFF97373);

  static const Color textPrimary = Color(0xFFE5E7EB);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textDisabled = Color(0xFF6B7280);
  static const LinearGradient appBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgPrimary, Color(0xFF243B55)],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [xPrimary, xGlow],
  );

  static const LinearGradient secondaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [oPrimary, oGlow],
  );

  static const LinearGradient winGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [winAccent, Color(0xFF16A34A)],
  );
}