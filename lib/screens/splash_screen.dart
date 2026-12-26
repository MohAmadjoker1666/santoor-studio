import 'package:flutter/material.dart';
import 'home_screen.dart';

const Color _bg = Color(0xFF07070A);
const Color _gold = Color(0xFFFFC14D);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Stack(
              children: [
                Image.asset('assets/images/splash_bg.jpg',
                    width: double.infinity, fit: BoxFit.fitWidth),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, _bg],
                        stops: [0.72, 1.0],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 40,
            right: 40,
            bottom: 60,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _progress(_controller.value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress(double value) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Container(
            height: 14,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _gold.withValues(alpha: 0.6)),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _gold,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: _gold.withValues(alpha: 0.7), blurRadius: 12),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Loading... ${(value * 100).floor()}%',
              style: const TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 22),
          const FittedBox(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: 'SANTOOR '),
                TextSpan(
                    text: 'STUDIO',
                    style: TextStyle(color: Color(0xFF5FE3F5))),
              ]),
              style: TextStyle(
                  color: Colors.white, fontSize: 30, letterSpacing: 4),
            ),
          ),
        ],
      ),
    );
  }
}
