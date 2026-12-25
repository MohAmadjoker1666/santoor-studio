import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _light = Color(0xFFFFE9B0);
const Color _bg = Color(0xFF151515);
const Color _panel = Color(0xFF1D1C1A);
const String _key = 'notebook_v1';

const _durations = ['گرد', 'سفید', 'سیاه', 'چنگ', 'دولاچنگ'];
const _types = ['نت', 'سکوت', 'خط میزان'];
const _accidentals = ['بدون', 'دیز', 'بمل', 'بکار', 'سری', 'کرن'];
const _solfege = ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'];

// ---------- فهرست قطعه‌ها ----------
class NotebookScreen extends StatefulWidget {
  const NotebookScreen({super.key});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  List<Map<String, dynamic>> _pieces = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (!mounted) return;
    setState(() {
      if (text != null) {
        _pieces = (jsonDecode(text) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_pieces));
  }

  Future<void> _open(Map<String, dynamic> piece) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SheetScreen(piece: piece, onChanged: _save),
      ),
    );
    if (mounted) setState(() {});
  }

  void _create() {
    final piece = <String, dynamic>{
      'title': '',
      'rhythm': '',
      'staves': 8,
      'notes': <dynamic>[],
    };
    _pieces.insert(0, piece);
    _save();
    _open(piece);
  }

  Future<void> _delete(int i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _panel,
        title: const Text('این قطعه حذف شود؟',
            textDirection: TextDirection.rtl),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('خیر'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _pieces.removeAt(i));
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _gold,
          title: const Text('دفترچه نت'),
        ),
        floatingActionButton: _loading
            ? null
            : FloatingActionButton.extended(
                backgroundColor: _gold,
                foregroundColor: _bg,
                onPressed: _create,
                icon: const Icon(Icons.add),
                label: const Text('قطعه جدید'),
              ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: _gold))
            : _pieces.isEmpty
                ? const Center(child: Text('هنوز قطعه‌ای ننوشته‌اید'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                    itemCount: _pieces.length,
                    itemBuilder: (context, i) {
                      final title = '${_pieces[i]['title']}';
                      return Card(
                        color: _panel,
                        child: ListTile(
                          leading: const Icon(Icons.music_note, color: _gold),
                          title: Text(title.isEmpty ? 'بدون نام' : title),
                          subtitle: Text('ضرب: ${_pieces[i]['rhythm']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(i),
                          ),
                          onTap: () => _open(_pieces[i]),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}

// ---------- صفحه نت ----------
class SheetScreen extends StatefulWidget {
  const SheetScreen({super.key, required this.piece, required this.onChanged});
  final Map<String, dynamic> piece;
  final VoidCallback onChanged;

  @override
  State<SheetScreen> createState() => _SheetScreenState();
}

class _SheetScreenState extends State<SheetScreen> {
  late final TextEditingController _title;
  late final TextEditingController _rhythm;
  int _type = 0;
  int _duration = 2;
  int _accidental = 0;
  bool _dot = false;
  Map<String, dynamic>? _selected;

  List<dynamic> get _notes => widget.piece['notes'] as List<dynamic>;
  int get _staves => widget.piece['staves'] as int;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: '${widget.piece['title']}');
    _rhythm = TextEditingController(text: '${widget.piece['rhythm']}');
  }

  @override
  void dispose() {
    _title.dispose();
    _rhythm.dispose();
    super.dispose();
  }

  void _change(VoidCallback action) {
    setState(action);
    widget.onChanged();
  }

  void _tap(Offset at, double width) {
    final g = width / 40;
    final s = ((at.dy - g * 8) / (g * 11)).round().clamp(0, _staves - 1);
    final x = (at.dx / width).clamp(0.12, 0.97).toDouble();

    for (final item in _notes) {
      final note = item as Map<String, dynamic>;
      final distance = ((note['x'] as num).toDouble() - x).abs() * width;
      if (note['s'] == s && distance < g * 1.5) {
        setState(() => _selected = identical(_selected, note) ? null : note);
        return;
      }
    }

    final bottom = g * 6 + s * g * 11 + g * 4;
    final p = ((bottom - at.dy) / (g / 2)).round().clamp(-6, 14);
    final note = <String, dynamic>{
      's': s,
      'x': x,
      'p': _type == 0 ? p : 4,
      't': _type,
      'd': _duration,
      'a': _type == 0 ? _accidental : 0,
      'o': _type != 2 && _dot,
    };
    _change(() {
      _notes.add(note);
      _selected = note;
    });
  }

  void _move(int dp, double dx) {
    final note = _selected;
    if (note == null) return;
    _change(() {
      if (note['t'] == 0) {
        note['p'] = ((note['p'] as int) + dp).clamp(-6, 14);
      }
      note['x'] =
          ((note['x'] as num).toDouble() + dx).clamp(0.12, 0.97).toDouble();
    });
  }

  void _remove() {
    if (_notes.isEmpty) return;
    _change(() {
      if (_selected != null) {
        _notes.remove(_selected);
      } else {
        _notes.removeLast();
      }
      _selected = null;
    });
  }

  String get _selectedName {
    final note = _selected;
    if (note == null) return '';
    if (note['t'] != 0) return _types[note['t'] as int];
    final name = _solfege[((note['p'] as int) + 2) % 7];
    final a = note['a'] as int;
    return a == 0 ? name : '$name ${_accidentals[a]}';
  }

  Widget _chips(List<String> items, int selected, ValueChanged<int> onPick,
      {Widget? extra}) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.all(2),
            child: ChoiceChip(
              label: Text(items[i]),
              selected: selected == i,
              selectedColor: _gold.withValues(alpha: 0.4),
              onSelected: (_) => setState(() => onPick(i)),
            ),
          ),
        if (extra != null) extra,
      ]),
    );
  }

  Widget _field(TextEditingController controller, String hint, String field,
      double size) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _gold),
    );
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      cursorColor: _gold,
      style: TextStyle(
          color: _gold, fontSize: size, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _gold.withValues(alpha: 0.75)),
        filled: true,
        fillColor: _panel,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        isDense: true,
      ),
      onChanged: (v) {
        widget.piece[field] = v;
        widget.onChanged();
      },
    );
  }

  Widget _icon(IconData icon, VoidCallback onTap) => IconButton(
        icon: Icon(icon, color: _gold, textDirection: TextDirection.ltr),
        onPressed: onTap,
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          foregroundColor: _gold,
          title: const Text('نوشتن نت'),
          actions: [
            TextButton(
              onPressed: () => _change(
                  () => widget.piece['staves'] = _staves + 4),
              child: const Text('+ خط', style: TextStyle(color: _light)),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView(children: [
                  const SizedBox(height: 8),
                  _field(_title, 'نام قطعه', 'title', 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 60),
                    child: _field(_rhythm, 'ضرب (مثلا 6/8)', 'rhythm', 15),
                  ),
                  LayoutBuilder(builder: (context, box) {
                    final width = box.maxWidth;
                    final g = width / 40;
                    return GestureDetector(
                      onTapUp: (d) => _tap(d.localPosition, width),
                      child: CustomPaint(
                        size: Size(width, g * 11 * _staves + g * 6),
                        painter: _SheetPainter(_notes, _staves, _selected),
                      ),
                    );
                  }),
                ]),
              ),
            ),
            Container(
              color: _panel,
              child: Column(children: [
                Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _icon(Icons.arrow_back, () => _move(0, -0.015)),
                      _icon(Icons.arrow_downward, () => _move(-1, 0)),
                      _icon(Icons.arrow_upward, () => _move(1, 0)),
                      _icon(Icons.arrow_forward, () => _move(0, 0.015)),
                      SizedBox(
                        width: 80,
                        child: Text(_selectedName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _light)),
                      ),
                      _icon(Icons.backspace_outlined, _remove),
                    ]),
                _chips(_types, _type, (i) => _type = i),
                _chips(
                  _durations,
                  _duration,
                  (i) => _duration = i,
                  extra: FilterChip(
                    label: const Text('نقطه‌دار'),
                    selected: _dot,
                    onSelected: (v) => setState(() => _dot = v),
                  ),
                ),
                _chips(_accidentals, _accidental, (i) => _accidental = i),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------- رسم کاغذ نت ----------
class _SheetPainter extends CustomPainter {
  _SheetPainter(this.notes, this.staves, this.selected);
  final List<dynamic> notes;
  final int staves;
  final Map<String, dynamic>? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final g = size.width / 40;
    final line = Paint()
      ..color = Colors.black
      ..strokeWidth = 1;

    for (int s = 0; s < staves; s++) {
      final top = g * 6 + s * g * 11;
      for (int i = 0; i < 5; i++) {
        canvas.drawLine(Offset(g, top + i * g),
            Offset(size.width - g, top + i * g), line);
      }
      _clef(canvas, Offset(g * 2.6, top + g * 3), g);
    }

    for (final item in notes) {
      final note = item as Map<String, dynamic>;
      final top = g * 6 + (note['s'] as int) * g * 11;
      final x = (note['x'] as num).toDouble() * size.width;
      final color = identical(note, selected)
          ? const Color(0xFFB8860B)
          : Colors.black;
      final type = note['t'] as int;
      if (type == 2) {
        canvas.drawLine(
            Offset(x, top),
            Offset(x, top + g * 4),
            Paint()
              ..color = color
              ..strokeWidth = 1.8);
      } else if (type == 1) {
        _rest(canvas, x, top, g, note['d'] as int, color);
        if (note['o'] == true) {
          canvas.drawCircle(Offset(x + g * 1.2, top + g * 1.5), g * 0.2,
              Paint()..color = color);
        }
      } else {
        _note(canvas, note, x, top, g, color);
      }
    }
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  void _clef(Canvas canvas, Offset o, double g) {
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.scale(g);
    final path = Path()
      ..moveTo(.15, .55)
      ..cubicTo(-.45, .35, -.35, -.75, .35, -.85)
      ..cubicTo(1.25, -.95, 1.55, .45, .85, .95)
      ..cubicTo(0, 1.5, -1.25, .9, -1.2, -.2)
      ..cubicTo(-1.15, -1.5, .9, -2.4, .95, -3.8)
      ..cubicTo(.98, -4.7, .65, -5, .4, -4.9)
      ..cubicTo(-.05, -4.6, -.15, -3.6, .05, -2.6)
      ..cubicTo(.3, -1.2, .6, .5, .75, 1.6)
      ..cubicTo(.95, 2.6, .1, 2.9, -.25, 2.3);
    canvas.drawPath(path, _stroke(Colors.black, .2));
    canvas.drawCircle(const Offset(0, 2.3), .32, Paint()..color = Colors.black);
    canvas.restore();
  }

  void _note(Canvas canvas, Map<String, dynamic> note, double x, double top,
      double g, Color color) {
    final p = note['p'] as int;
    final d = note['d'] as int;
    final bottom = top + g * 4;
    final y = bottom - p * g / 2;
    final fill = Paint()..color = color;

    // خطوط کمکی
    for (int i = -2; i >= p; i -= 2) {
      final ly = bottom - i * g / 2;
      canvas.drawLine(Offset(x - g, ly), Offset(x + g, ly), _stroke(color, 1));
    }
    for (int i = 10; i <= p; i += 2) {
      final ly = bottom - i * g / 2;
      canvas.drawLine(Offset(x - g, ly), Offset(x + g, ly), _stroke(color, 1));
    }

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(-math.pi / 9);
    canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: g * 1.35, height: g * 0.95),
        d >= 2 ? fill : _stroke(color, g * 0.22));
    canvas.restore();

    if (d >= 1) {
      final up = p < 4;
      final sx = up ? x + g * 0.6 : x - g * 0.6;
      final end = up ? y - g * 3.3 : y + g * 3.3;
      canvas.drawLine(Offset(sx, y), Offset(sx, end), _stroke(color, 1.4));
      for (int f = 0; f < d - 2; f++) {
        final dir = up ? 1.0 : -1.0;
        final fy = end + dir * f * g * 0.8;
        final flag = Path()
          ..moveTo(sx, fy)
          ..quadraticBezierTo(
              sx + g * 1.3, fy + dir * g * 0.8, sx + g * 0.8, fy + dir * g * 2);
        canvas.drawPath(flag, _stroke(color, g * 0.22));
      }
    }

    if (note['o'] == true) {
      canvas.drawCircle(Offset(x + g * 1.2, p.isEven ? y - g / 2 : y),
          g * 0.2, fill);
    }
    _accidentalSign(canvas, note['a'] as int, x - g * 1.6, y, g, color);
  }

  void _accidentalSign(
      Canvas canvas, int a, double x, double y, double g, Color color) {
    final thin = _stroke(color, g * 0.14);
    final thick = _stroke(color, g * 0.28);
    void l(double x1, double y1, double x2, double y2, Paint p) =>
        canvas.drawLine(Offset(x + x1 * g, y + y1 * g),
            Offset(x + x2 * g, y + y2 * g), p);

    if (a == 1) {
      // دیز
      l(-.25, -1.2, -.25, 1.2, thin);
      l(.25, -1.3, .25, 1.1, thin);
      l(-.55, -.3, .55, -.6, thick);
      l(-.55, .6, .55, .3, thick);
    } else if (a == 2) {
      // بمل
      l(-.3, -1.8, -.3, .6, thin);
      final bowl = Path()
        ..moveTo(x - .3 * g, y - .2 * g)
        ..cubicTo(x + .7 * g, y - .8 * g, x + .7 * g, y + .1 * g,
            x - .3 * g, y + .6 * g);
      canvas.drawPath(bowl, thin);
    } else if (a == 3) {
      // بکار
      l(-.3, -1.3, -.3, .6, thin);
      l(.3, -.6, .3, 1.3, thin);
      l(-.3, -.35, .3, -.55, thick);
      l(-.3, .55, .3, .35, thick);
    } else if (a == 4) {
      // سری
      l(-.35, -1.3, -.35, 1.3, thin);
      l(.15, -1.3, .15, 1.3, thin);
      l(-.7, -.7, .7, 0, thin);
      l(.7, 0, -.7, .7, thin);
    } else if (a == 5) {
      // کرن
      l(-.3, -.7, -.3, 1.8, thin);
      l(-.3, -.7, .55, 0, thick);
      l(.55, 0, -.3, .7, thick);
    }
  }

  void _rest(Canvas canvas, double x, double top, double g, int d,
      Color color) {
    final fill = Paint()..color = color;
    if (d == 0) {
      canvas.drawRect(Rect.fromLTWH(x - g * .7, top + g, g * 1.4, g * .5), fill);
    } else if (d == 1) {
      canvas.drawRect(
          Rect.fromLTWH(x - g * .7, top + g * 1.5, g * 1.4, g * .5), fill);
    } else if (d == 2) {
      final path = Path()
        ..moveTo(x - g * .3, top + g * .6)
        ..lineTo(x + g * .4, top + g * 1.5)
        ..lineTo(x - g * .2, top + g * 2.2)
        ..lineTo(x + g * .4, top + g * 3)
        ..quadraticBezierTo(
            x - g * .7, top + g * 2.7, x + g * .1, top + g * 3.6);
      canvas.drawPath(path, _stroke(color, g * .28));
    } else {
      canvas.drawLine(Offset(x + g * .5, top + g),
          Offset(x - g * .3, top + g * 3.5), _stroke(color, g * .16));
      for (int f = 0; f < d - 2; f++) {
        final y = top + g * (1.3 + f);
        final dx = -f * g * .3;
        canvas.drawCircle(Offset(x - g * .5 + dx, y), g * .25, fill);
        canvas.drawLine(Offset(x - g * .5 + dx, y + g * .2),
            Offset(x + g * .4 + dx, y - g * .2), _stroke(color, g * .16));
      }
    }
  }

  @override
  bool shouldRepaint(_SheetPainter old) => true;
}
