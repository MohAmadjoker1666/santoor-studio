import 'package:flutter/material.dart';
import 'tuner_screen.dart';
import 'metronome_screen.dart';
import 'notebook_screen.dart';
import 'santoor_screen.dart';
import 'knowledge_screen.dart';
import 'santur_style_screen.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _sky = Color(0xFF87CEEB);
const Color _bg = Color(0xFF101010);
const Color _card = Color(0xFF202020);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    const icons = [Icons.history_edu, Icons.people_alt_outlined, Icons.school_outlined];
    const subtitles = [
      'آشنایی با سازهای ایرانی',
      'بزرگان موسیقی ایران',
      'دستگاه، ردیف، نت و ضرب',
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          leading: const Icon(Icons.music_note, color: _gold, size: 29),
          title: const Text(
            'Santoor Studio',
            style: TextStyle(
                color: _gold, fontSize: 23, fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          // همه صفحه یک بار ساخته می‌شود تا اسکرول روان باشد
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: RepaintBoundary(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _creator(),
                  const SizedBox(height: 16),
                  _welcome(),
                  const SizedBox(height: 28),
                  _title(Icons.dashboard_rounded, 'ابزارهای موسیقی', _gold),
                  _tile(context, 'Tuner', 'تنظیم و تشخیص کوک سنتور',
                      Icons.graphic_eq, const Color(0xFF43C982),
                      const TunerScreen()),
                  _tile(context, 'Virtual Santoor', 'سنتور مجازی و نوازندگی',
                      Icons.music_note, _gold, const SantoorScreen()),
                  _tile(context, 'Metronome', 'تنظیم سرعت و ضرب آهنگ',
                      Icons.timer_outlined, const Color(0xFF70B7FF),
                      const MetronomeScreen()),
                  _tile(context, 'Music Notebook', 'یادداشت ها و قطعات موسیقی',
                      Icons.menu_book_outlined, const Color(0xFFC49AFF),
                      const NotebookScreen()),
                  const SizedBox(height: 18),
                  _title(Icons.auto_stories, 'دانستنی‌های موسیقی', _sky),
                  for (int i = 0; i < knowledgeTitles.length; i++)
                    _tile(context, knowledgeTitles[i], subtitles[i], icons[i],
                        _sky, KnowledgeScreen(section: i)),
                  const SanturStyleSection(),
                  const SizedBox(height: 25),
                  const Text(
                    '© 2026 Team Naghipor - All rights reserved',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _creator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _gold.withValues(alpha: 0.6)),
      ),
      child: const Column(
        children: [
          Text('سازنده: تیم Naghipor',
              style: TextStyle(
                  color: _gold, fontSize: 17, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          SelectableText('mohamadnaghipor0@gmail.com',
              textDirection: TextDirection.ltr,
              style: TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _welcome() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF302719), Color(0xFF202020)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.4)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Icon(Icons.music_note, color: _gold, size: 55)),
          SizedBox(height: 12),
          Text('خوش آمدید',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text('همه ابزارهای مورد نیاز نوازندگان سنتور، در یک مکان.',
              style: TextStyle(color: Colors.white70, height: 1.8)),
          SizedBox(height: 20),
          Text('YOUR MUSIC COMPANION',
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  color: _gold,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _title(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(width: 10),
          Text(text,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle,
      IconData icon, Color color, Widget page) {
    return Card(
      color: _card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF51432C), width: 0.7),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
        leading: Icon(icon, color: color, size: 29),
        title: Text(title,
            style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
        trailing: const Icon(Icons.arrow_back_ios_new,
            color: Colors.white38, size: 16),
        onTap: () => _open(context, page),
      ),
    );
  }
}
