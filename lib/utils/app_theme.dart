import 'package:flutter/material.dart';

class AppTheme {
  // Color palette for the neon/glowing theme
  static const Color backgroundColor = Color(0xFF0A0A0A);
  static const Color primaryColor = Color(0xFF00FFFF);    // Cyan
  static const Color secondaryColor = Color(0xFFFF00FF);  // Magenta
  static const Color accentColor = Color(0xFFFFFF00);     // Yellow
  static const Color textColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFF1A1A1A);
  
  // Dot colors for the game
  static const List<Color> dotColors = [
    Color(0xFF00FFFF), // Cyan
    Color(0xFFFF00FF), // Magenta
    Color(0xFFFFFF00), // Yellow
    Color(0xFF00FF00), // Green
    Color(0xFFFF0080), // Pink
    Color(0xFF8000FF), // Purple
  ];
  
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.cyan,
      scaffoldBackgroundColor: backgroundColor,
      cardColor: cardColor,
      
      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: textColor),
      ),
      
      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textColor,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        displayMedium: TextStyle(
          color: textColor,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: textColor,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: textColor,
          fontSize: 14,
        ),
      ),
      
      // Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          elevation: 8,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }
  
  // Glow effect for dots
  static BoxShadow glowEffect(Color color, {double blurRadius = 10}) {
    return BoxShadow(
      color: color.withOpacity(0.6),
      blurRadius: blurRadius,
      spreadRadius: 2,
    );
  }
  
  // Animation durations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);
}