import 'package:flutter/material.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
      animationBehavior: AnimationBehavior.preserve,
    );
    _controller.forward().then((_) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _persian(int number) {
    const digits = '۰۱۲۳۴۵۶۷۸۹';
    return number.toString().split('').map((d) => digits[int.parse(d)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B10),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Image.asset('assets/images/splash.jpg',
                    fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 10, 40, 50),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final percent = (_controller.value * 100).floor();
                  return Column(
                    children: [
                      LinearProgressIndicator(
                        value: _controller.value,
                        minHeight: 6,
                        color: const Color(0xFFE4BD75),
                        backgroundColor: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'در حال بارگذاری... ${_persian(percent)}٪',
                        style: const TextStyle(
                          color: Color(0xFFE4BD75),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
