import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const SantoorStudio());
}

class SantoorStudio extends StatelessWidget {
  const SantoorStudio({super.key});

  // رنگ‌های اصلی تم مشکی-طلایی
  static const Color goldColor = Color(0xFFE4BD75);
  static const Color bgColor = Color(0xFF121212);
  static const Color surfaceColor = Color(0xFF242424);
  static const Color accentGreen = Color(0xFF43C982);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Santoor Studio',

      // ---------- پشتیبانی رسمی فارسی و راست‌چین ----------
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [
        Locale('fa', 'IR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        // اجبار به راست‌چین بودن کل برنامه
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },

      // ---------- تم مشکی-طلایی حرفه‌ای ----------
      theme: _buildDarkGoldTheme(),

      home: const SplashScreen(),
    );
  }

  ThemeData _buildDarkGoldTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgColor,

      colorScheme: const ColorScheme.dark(
        primary: goldColor,
        onPrimary: Color(0xFF101010),
        secondary: accentGreen,
        onSecondary: Color(0xFF101010),
        surface: surfaceColor,
        onSurface: Color(0xFFF5F5F5),
        background: bgColor,
        onBackground: Color(0xFFF5F5F5),
        error: Color(0xFFCF6679),
        onError: Color(0xFF101010),
        outline: Color(0xFF3A3A3A),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: goldColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: goldColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: goldColor),
      ),

      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF3A3A3A), width: 1),
        ),
      ),

      iconTheme: const IconThemeData(
        color: goldColor,
      ),

      dividerTheme: const DividerThemeData(
        color: Color(0xFF3A3A3A),
        thickness: 1,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: goldColor,
          foregroundColor: const Color(0xFF101010),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: goldColor,
          side: const BorderSide(color: goldColor, width: 1.2),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldColor,
        ),
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: goldColor,
        inactiveTrackColor: const Color(0xFF3A3A3A),
        thumbColor: goldColor,
        overlayColor: goldColor.withOpacity(0.15),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        labelStyle: const TextStyle(color: goldColor),
        hintStyle: const TextStyle(color: Color(0xFF9E9E9E)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: goldColor, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3A3A3A)),
        ),
      ),
    );
  }
}
