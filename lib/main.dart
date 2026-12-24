import 'package:flutter/material.dart';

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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color gold = Color(0xFFE4BD75);

  final List<Map<String, dynamic>> tools = const [
    {
      'title': 'Tuner',
      'subtitle': 'تنظیم و تشخیص کوک سنتور',
      'icon': Icons.graphic_eq,
    },
    {
      'title': 'Virtual Santoor',
      'subtitle': 'سنتور مجازی و نوازندگی',
      'icon': Icons.piano,
    },
    {
      'title': 'Metronome',
      'subtitle': 'تنظیم سرعت و ضرب‌آهنگ',
      'icon': Icons.timer_outlined,
    },
    {
      'title': 'Music Notebook',
      'subtitle': 'یادداشت‌ها و قطعات موسیقی',
      'icon': Icons.menu_book_outlined,
    },
    {
      'title': 'Sound Analyzer',
      'subtitle': 'تحلیل و بررسی فرکانس صدا',
      'icon': Icons.multiline_chart,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF121212),
          elevation: 0,
          title: const Text(
            'Santoor Studio',
            style: TextStyle(
              color: gold,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: false,
          leading: const Icon(
            Icons.music_note,
            color: gold,
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 15),

              const Text(
                'خوش آمدید',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'جعبه ابزار حرفه‌ای نوازندگان سنتور',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white60,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'ابزارهای موسیقی',
                style: TextStyle(
                  fontSize: 19,
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              ...tools.map((tool) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: ToolCard(
                    title: tool['title'],
                    subtitle: tool['subtitle'],
                    icon: tool['icon'],
                  ),
                );
              }),

              const SizedBox(height: 25),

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

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class ToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const ToolCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF242424),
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
            color: const Color(0xFFE4BD75),
            size: 27,
          ),
        ),
        title: Text(
          title,
          textDirection: TextDirection.ltr,
          style: const TextStyle(
            color: Color(0xFFE4BD75),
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
              content: Text('$title به‌زودی آماده می‌شود'),
              backgroundColor: const Color(0xFF383838),
            ),
          );
        },
      ),
    );
  }
}
