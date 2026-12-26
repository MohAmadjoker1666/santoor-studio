import 'package:flutter/material.dart';
import 'tuner_screen.dart';
import 'metronome_screen.dart';
import 'notebook_screen.dart';
import 'santoor_screen.dart';
import 'knowledge_screen.dart';
import 'santur_style_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color gold = Color(0xFFE4BD75);
  static const Color sky = Color(0xFF87CEEB);
  static const Color background = Color(0xFF101010);
  static const Color cardColor = Color(0xFF202020);

  static const String logoPath =
      'assets/images/santoor_logo.png';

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
      'icon': Icons.music_note,
      'color': gold,
    },
    {
      'title': 'Metronome',
      'subtitle': 'تنظیم سرعت و ضرب آهنگ',
      'icon': Icons.timer_outlined,
      'color': Color(0xFF70B7FF),
    },
    {
      'title': 'Music Notebook',
      'subtitle': 'یادداشت ها و قطعات موسیقی',
      'icon': Icons.menu_book_outlined,
      'color': Color(0xFFC49AFF),
    },
  ];

  static const List<IconData> knowledgeIcons = [
    Icons.history_edu,
    Icons.people_alt_outlined,
    Icons.school_outlined,
  ];

  static const List<String> knowledgeSubtitles = [
    'آشنایی با سازهای ایرانی',
    'بزرگان موسیقی ایران',
    'دستگاه، ردیف، نت و ضرب',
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
              letterSpacing: 0.5,
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.all(7),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                logoPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.music_note,
                    color: gold,
                    size: 29,
                  );
                },
              ),
            ),
          ),
          centerTitle: false,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildCreator(),
              const SizedBox(height: 16),
              _buildWelcome(),
              const SizedBox(height: 28),
              _buildSectionTitle(
                  Icons.dashboard_rounded, 'ابزارهای موسیقی', gold),
              const SizedBox(height: 18),

              ...tools.map(
                (tool) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ToolCard(
                    title: tool['title'] as String,
                    subtitle: tool['subtitle'] as String,
                    icon: tool['icon'] as IconData,
                    color: tool['color'] as Color,
                    onTap: () => _openTool(context, tool['title'] as String),
                  ),
                ),
              ),

              const SizedBox(height: 18),
              _buildSectionTitle(
                  Icons.auto_stories, 'دانستنی‌های موسیقی', sky),
              const SizedBox(height: 18),

              for (int i = 0; i < knowledgeTitles.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ToolCard(
                    title: knowledgeTitles[i],
                    subtitle: knowledgeSubtitles[i],
                    icon: knowledgeIcons[i],
                    color: sky,
                    titleDirection: TextDirection.rtl,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => KnowledgeScreen(section: i),
                      ),
                    ),
                  ),
                ),

              const SanturStyleSection(),

              const SizedBox(height: 25),

              const Center(
                child: Text(
                  '© 2026 Team Naghipor - All rights reserved',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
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

  void _openTool(BuildContext context, String title) {
    Widget? screen;
    if (title == 'Tuner') screen = const TunerScreen();
    if (title == 'Virtual Santoor') screen = const SantoorScreen();
    if (title == 'Metronome') screen = const MetronomeScreen();
    if (title == 'Music Notebook') screen = const NotebookScreen();

    if (screen != null) {
      final Widget page = screen;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => page),
      );
    }
  }

  Widget _buildCreator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(0.6)),
      ),
      child: const Column(
        children: [
          Text(
            'سازنده: تیم Naghipor',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: gold,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          SelectableText(
            'mohamadnaghipor0@gmail.com',
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF302719),
            Color(0xFF201C17),
            Color(0xFF202020),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(
          color: gold.withOpacity(0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(0.06),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                logoPath,
                height: 175,
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 90,
                    child: Center(
                      child: Icon(
                        Icons.music_note,
                        color: gold,
                        size: 55,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'خوش آمدید',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'همه ابزارهای مورد نیاز نوازندگان سنتور، در یک مکان.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.8,
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: gold.withOpacity(0.13),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: gold.withOpacity(0.35),
              ),
            ),
            child: const Text(
              'YOUR MUSIC COMPANION',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: gold,
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final TextDirection titleDirection;

  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.titleDirection = TextDirection.ltr,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HomeScreen.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF51432C),
          width: 0.7,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 17,
            ),
            child: Row(
              children: [
                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        textDirection: titleDirection,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white38,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
