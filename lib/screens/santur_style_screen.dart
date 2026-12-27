import 'package:flutter/material.dart';

const Color _mint = Color(0xFF8FD3C1);
const Color _mintSoft = Color(0xFFCDE9E2);
const Color _bg = Color(0xFF101010);
const Color _card = Color(0xFF202020);

const String _oldText = '''
در گذشته سنتور بیشتر با مضراب بدون نمد نواخته می‌شد و صدایی شفاف و تیز داشت.
آموزش سینه‌به‌سینه بود و هنرجو با گوش دادن و تکرار از استاد می‌آموخت.
ردیف پایه اصلی نوازندگی بود و بداهه‌نوازی اهمیت زیادی داشت.
در اجرا، حال‌وهوا و نزدیکی به آواز بیش از سرعت و پیچیدگی اهمیت داشت.
محمدصادق‌خان سرورالملک از سنتورنوازان نامدار دوره قاجار بود.
خانواده سماعی، به‌ویژه حبیب سماعی، در رساندن این هنر به نسل‌های بعد نقش بزرگی داشتند.''';

const String _newText = '''
ابوالحسن صبا با آموزش و نت‌نویسی به ماندگاری شیوه‌های سنتورنوازی کمک کرد.
رضا ورزنده با صدای خاص ساز و بداهه‌نوازی خود، سبکی متمایز داشت.
فرامرز پایور آموزش را نظام‌مند کرد و با قطعات خود تکنیک سنتور را بسیار گسترش داد.
پرویز مشکاتیان با آثار خود حال‌وهوایی تازه به سنتورنوازی بخشید.
استفاده از مضراب نمددار رواج یافت و صدای نرم‌تری پدید آورد.
در شیوه نو، که اردوان کامکار از چهره‌های اصلی آن است، دو دست نقشی برابرتر دارند.
آرپژ، چندصدایی، سرعت بالا و کوک‌های تازه از ویژگی‌های شیوه‌های امروزی است.''';

const String _vakhanText = '''
در گذشته، کوک سنتور بیشتر بر اساس فواصل موسیقی اصیل ایرانی و ویژگی‌های دستگاه‌های موسیقی انجام می‌شد. به همین دلیل، در شیوه‌های قدیمی نوازندگی، نت واخوان را معمولاً روی کرن کوک می‌کردند؛ زیرا این نت با فضای صوتی و فواصل مورد استفاده در موسیقی آن دوران هماهنگی داشت. واخوان در سنتور نقش مهمی در ایجاد صدای زمینه و همراهی با ملودی دارد و انتخاب نت آن تأثیر زیادی بر رنگ و حال‌وهوای موسیقی می‌گذارد.

این شیوهٔ کوک در حدود سال ۱۳۵۵ دستخوش تغییر شد. در آن زمان، استاد پشنگ کامکار این شیوهٔ جدید را مطرح کرد و نت واخوان را به‌جای کرن روی دو قرار داد. این تغییر به‌تدریج مورد توجه نوازندگان دیگر نیز قرار گرفت و استاد پرویز مشکاتیان هم از این شیوه استفاده کرد و به گسترش آن کمک کرد. با این حال، استاد فرامرز پایور همچنان به شیوهٔ سنتی خود وفادار ماند و نت واخوان را تغییر نداد و همان کوک قدیمی را حفظ کرد.

این تفاوت در شیوهٔ کوک، نشان‌دهندهٔ دو نگاه متفاوت به صدادهی سنتور و نقش واخوان در موسیقی ایرانی است. در شیوهٔ جدید، استفاده از نت دو می‌تواند فضای صوتی متفاوتی ایجاد کند و در برخی قطعات هماهنگی بیشتری با ملودی و ساختار اجرایی به وجود آورد. در مقابل، شیوهٔ قدیمی با حفظ نت کرن، رنگ و حال‌وهوای خاصی از موسیقی سنتی ایرانی را حفظ می‌کند. بنابراین، تغییر واخوان از کرن به دو را می‌توان یکی از تحولات مهم در شیوهٔ نوازندگی و کوک سنتور در دورهٔ معاصر دانست.''';

const List<String> _vakhanPhotos = [
  'assets/images/vakhan1.jpg',
  'assets/images/vakhan2.jpg',
  'assets/images/vakhan3.jpg',
  'assets/images/vakhan4.jpg',
];

const List<List<String>> _parts = [
  ['شیوه سنتورنوازی در قدیم', 'مضراب، آموزش و استادان قدیم', _oldText],
  ['تغییرات و سبک‌های نو', 'از صبا و پایور تا امروز', _newText],
  ['تغییر نت واخوان', 'از گذشته تا امروز', _vakhanText],
];

class SanturStyleSection extends StatelessWidget {
  const SanturStyleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        const Row(
          children: [
            Icon(Icons.music_note, color: _mint, size: 23),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'شیوه سنتورنوازی در قدیم',
                style: TextStyle(
                    color: _mint, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        for (final part in _parts)
          Card(
            color: _card,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 14),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
              leading: const Icon(Icons.auto_stories, color: _mint, size: 29),
              title: Text(part[0],
                  style: const TextStyle(
                      color: _mint, fontWeight: FontWeight.bold)),
              subtitle: Text(part[1],
                  style: const TextStyle(color: _mintSoft, fontSize: 12)),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => _StylePage(
                    title: part[0],
                    text: part[2],
                    photos: part[2] == _vakhanText ? _vakhanPhotos : const [],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StylePage extends StatelessWidget {
  const _StylePage(
      {required this.title, required this.text, required this.photos});
  final String title;
  final String text;
  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _mint,
        title: Text(title,
            style: const TextStyle(color: _mint, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(text,
              textAlign: TextAlign.start,
              style: const TextStyle(
                  color: _mintSoft, fontSize: 16, height: 2.1)),
          for (final photo in photos)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(photo,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    cacheWidth: 900),
              ),
            ),
        ],
      ),
    );
  }
}
