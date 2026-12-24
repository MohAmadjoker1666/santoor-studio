import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color gold = Color(0xFFE4BD75);
  static const Color background = Color(0xFF121212);
  static const Color cardColor = Color(0xFF242424);

  static const List<Map<String, dynamic>> tools = [
    {
      'title': 'Tuner',
      'subtitle': 'تنظیم و تشخیص کوک سنتور',
      'icon': Icons.graphic_eq,
      'color': Color(0xFF43C982),
    },
    {
      'title': 'Virtual Santoor',
      'subtitle': 'سنتور مجازی و نوازندگی',
      'icon': Icons.piano,
      'color': gold,
    },
    {
      'title': 'Metronome',
      'subtitle': 'تنظیم سرعت و ضرب آهنگ',
      'icon': Icons.timer_outlined,
      'color': gold,
    },
    {
      'title': 'Music Notebook',
      'subtitle': 'یادداشت ها و قطعات موسیقی',
      'icon': Icons.menu_book_outlined,
      'color': gold,
    },
    {
      'title': 'Sound Analyzer',
      'subtitle': 'تحلیل و بررسی فرکانس صدا',
      'icon': Icons.multiline_chart,
      'color': Color(0xFFFFA451),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          elevation: 0,
          title: const Text(
            'Santoor Studio',
            style: TextStyle(
              color: gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: const Icon(
            Icons.music_note,
            color: gold,
          ),
          centerTitle: false,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 15),

              const Text(
                'خوش آمدید',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'جعبه ابزار حرفه ای نوازندگان سنتور',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white60,
                ),
              ),

              const SizedBox(height: 32),

              const Text(
                'ابزارهای موسیقی',
                style: TextStyle(
                  fontSize: 20,
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              ...tools.map(
                (tool) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ToolCard(
                    title: tool['title'] as String,
                    subtitle: tool['subtitle'] as String,
                    icon: tool['icon'] as IconData,
                    color: tool['color'] as Color,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Center(
                child: Text(
                  'SANTOOR STUDIO',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 12,
                    letterSpacing: 3,
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HomeScreen.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF51432C),
          width: 0.7,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFF382F20),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: color,
            size: 27,
          ),
        ),
        title: Text(
          title,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white38,
          size: 17,
        ),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$title به زودی آماده می شود'),
              backgroundColor: const Color(0xFF383838),
            ),
          );
        },
      ),
    );
  }
}
