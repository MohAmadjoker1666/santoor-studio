
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SantoorStudio());
}

class SantoorStudio extends StatelessWidget {
  const SantoorStudio({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Santoor Studio',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE4BD75),
          secondary: Color(0xFF43C982),
          surface: Color(0xFF242424),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
