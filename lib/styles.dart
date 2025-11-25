import 'package:flutter/material.dart';

class AppStyles {
  static final Color primary = Color(0xFF0B1B2B);
  static final Color accent = Color(0xFF1F6FEB);

  static ThemeData get themeData => ThemeData(
    primaryColor: primary,
    colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.indigo).copyWith(secondary: accent),
    scaffoldBackgroundColor: Color(0xFFF5F7FA),
    appBarTheme: AppBarTheme(backgroundColor: primary, foregroundColor: Colors.white),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: EdgeInsets.symmetric(vertical:14, horizontal:20),
      ),
    ),
  );

  static TextStyle cardTitle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black);
  static TextStyle priceStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black);
  static TextStyle stockStyle = TextStyle(color: Colors.grey);
}
