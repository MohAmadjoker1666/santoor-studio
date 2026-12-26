import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'knowledge_instruments.dart';
import 'knowledge_musicians.dart';

const Color _sky = Color(0xFF87CEEB);
const Color _bg = Color(0xFF101010);
const Color _card = Color(0xFF202020);

const List<String> knowledgeTitles = [
  'تاریخچه سازهای ایرانی',
  'زندگی‌نامه موسیقی‌دانان معروف',
  'تئوری و اصطلاحات موسیقی',
];

const List<List<String>> _theoryData = [
  ['ردیف', 'مجموعه منظم گوشه‌های موسیقی ایرانی که سینه‌به‌سینه منتقل شده است.'],
  ['دستگاه', 'مجموعه‌ای از گوشه‌ها با ساختار و حال‌وهوای مشخص. هفت دستگاه: شور، ماهور، همایون، سه‌گاه، چهارگاه، نوا و راست‌پنجگاه.'],
  ['آواز', 'مجموعه‌ای کوچک‌تر و وابسته به دستگاه، مانند ابوعطا، دشتی، افشاری، بیات ترک و بیات اصفهان.'],
  ['گوشه', 'کوچک‌ترین بخش مستقل ردیف با ملودی و نام خاص خود.'],
  ['کُرُن', 'علامتی که نت را حدود ربع پرده بم‌تر می‌کند. اندازه دقیق آن در اجرا ثابت نیست.'],
  ['سُری', 'علامتی که نت را حدود ربع پرده زیرتر می‌کند.'],
  ['دیز، بمل، بکار', 'دیز نیم‌پرده زیرتر و بمل نیم‌پرده بم‌تر می‌کند. بکار این تغییرها را لغو می‌کند.'],
  ['کشش نت‌ها', 'گرد برابر دو سفید، سفید برابر دو سیاه، سیاه برابر دو چنگ و چنگ برابر دو دولاچنگ است.'],
  ['میزان', 'عدد بالا تعداد واحدهای هر میزان و عدد پایین نوع واحد را نشان می‌دهد. در 6/8 شش چنگ در هر میزان است.'],
  ['پیش‌درآمد', 'قطعه‌ای ضربی و معمولاً سنگین که در آغاز اجرا نواخته می‌شود.'],
  ['چهارمضراب', 'قطعه‌ای سازی و معمولاً تند با الگوی تکرارشونده.'],
  ['تصنیف', 'ترانه‌ای با وزن مشخص که همراه ساز خوانده می‌شود.'],
  ['رِنگ', 'قطعه‌ای ضربی و شاد که بیشتر در پایان اجرا می‌آید.'],
];

const List<List<List<String>>> _data = [
  instrumentsData,
  musiciansData,
  _theoryData,
];

class KnowledgeScreen extends StatelessWidget {
  const KnowledgeScreen({super.key, required this.section});
  final int section;

  Future<void> _openWiki(BuildContext context, String title) async {
    final url = Uri.https('fa.wikipedia.org', '/wiki/Special:Search',
        {'search': title, 'go': 'Go'});
    bool ok = false;
    try {
      ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('مرورگر باز نشد')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _sky,
          title: Text(knowledgeTitles[section],
              style: const TextStyle(fontSize: 18)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            for (final item in _data[section])
              Card(
                color: _card,
                child: ExpansionTile(
                  iconColor: _sky,
                  collapsedIconColor: _sky,
                  title: Text(item[0],
                      style: const TextStyle(
                          color: _sky, fontWeight: FontWeight.bold)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Text(item[1],
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                            color: Colors.white70, height: 1.9)),
                    // دکمه فقط برای زندگی‌نامه‌ها
                    if (section == 1) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _sky,
                          side: const BorderSide(color: _sky),
                        ),
                        onPressed: () => _openWiki(
                            context,
                            item.length > 2
                                ? item[2]
                                : item[0].split(' (').first),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(
                            'اطلاعات بیشتر (${item[0].split(' (').first})'),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
