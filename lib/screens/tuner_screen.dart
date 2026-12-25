import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _light = Color(0xFFFFE9B0);
const Color _dark = Color(0xFF8C6A2F);
const Color _bg = Color(0xFF151515);
const Color _panel = Color(0xFF1D1C1A);

const LinearGradient _metal = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [_light, _gold, _dark, _gold],
);

const _names = ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'];
const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];
const _semis = [0, 2, 4, 5, 7, 9, 11];
const _accShort = ['', 'کرن', 'سری', '♭', '♯'];
const _accLong = ['♮ بکار', 'کرن', 'سری', '♭ بمل', '♯ دیز'];

class _Note {
  _Note(this.name, this.acc, this.octave, this.cents, this.target);
  final int name, acc, octave;
  final double cents, target;
}

class TunerScreen extends StatefulWidget {
  const TunerScreen({super.key});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> {
  static const int _rate = 44100;
  static const int _frame = 4096;

  final AudioRecorder _recorder = AudioRecorder();
  late final AppLifecycleListener _life;
  StreamSubscription<Uint8List>? _sub;
  final List<double> _samples = [];
  final List<double> _recent = [];
  final List<double?> _graph = [];
  final List<double> _levels = [];
  int? _oddByte;
  int _total = 0;

  bool _listening = false;
  bool _busy = false;
  bool _noisy = false;
  double _freq = 0;
  double _ref = 440;
  double _koron = 50;
  double _sori = 50;
  bool _manual = false;
  int _selName = 5;
  int _selAcc = 0;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onPause: _stop);
    WidgetsBinding.instance.addPostFrameCallback((_) => _toggle());
  }

  @override
  void dispose() {
    _life.dispose();
    _sub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      if (_listening) {
        await _stop();
      } else {
        await _start();
      }
    } catch (e) {
      _message('خطا در میکروفون: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> _start() async {
    if (!await _recorder.hasPermission()) {
      _message('اجازه میکروفون داده نشد');
      return;
    }
    _samples.clear();
    _recent.clear();
    _graph.clear();
    _levels.clear();
    _oddByte = null;
    _total = 0;
    final stream = await _recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: _rate,
      numChannels: 1,
    ));
    if (!mounted) return;
    _sub = stream.listen(_onData);
    setState(() => _listening = true);
  }

  Future<void> _stop() async {
    if (!_listening) return;
    await _sub?.cancel();
    await _recorder.stop();
    if (!mounted) return;
    setState(() {
      _listening = false;
      _noisy = false;
      _freq = 0;
    });
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _soon() => _message('این بخش به‌زودی اضافه می‌شود');

  void _onData(Uint8List chunk) {
    final bytes =
        Uint8List.fromList([if (_oddByte != null) _oddByte!, ...chunk]);
    _oddByte = bytes.length.isOdd ? bytes.last : null;
    final data = ByteData.sublistView(bytes);
    for (int i = 0; i + 1 < bytes.length; i += 2) {
      _samples.add(data.getInt16(i, Endian.little) / 32768.0);
      _total++;
    }
    if (_samples.length > _frame * 2) {
      _samples.removeRange(0, _samples.length - _frame);
    }
    while (_samples.length >= _frame) {
      _analyze(Float64List.fromList(_samples.sublist(0, _frame)));
      _samples.removeRange(0, _frame ~/ 2);
    }
  }

  void _analyze(Float64List x) {
    double energy = 0;
    for (final v in x) {
      energy += v * v;
    }
    final level = math.sqrt(energy / x.length);
    final f = level < 0.005 ? null : _yin(x);

    if (f != null) {
      if (_recent.isNotEmpty &&
          (1200 * math.log(f / _recent.last) / math.ln2).abs() > 80) {
        _recent.clear();
      }
      _recent.add(f);
      if (_recent.length > 5) _recent.removeAt(0);
      final sorted = [..._recent]..sort();
      _freq = sorted[sorted.length ~/ 2];
    }
    _noisy = level >= 0.005 && f == null;
    _graph.add(f == null ? null : _match(_freq).cents);
    if (_graph.length > 90) _graph.removeAt(0);
    _levels.add(level);
    if (_levels.length > 70) _levels.removeAt(0);
    if (mounted) setState(() {});
  }

  // الگوریتم YIN
  double? _yin(Float64List x) {
    final int w = x.length ~/ 2;
    const int tauMin = _rate ~/ 1600;
    const int tauMax = _rate ~/ 80;
    final d = Float64List(tauMax + 1);
    d[0] = 1;
    double running = 0;
    for (int tau = 1; tau <= tauMax; tau++) {
      double sum = 0;
      for (int i = 0; i < w; i++) {
        final diff = x[i] - x[i + tau];
        sum += diff * diff;
      }
      running += sum;
      d[tau] = running > 0 ? sum * tau / running : 1;
    }
    for (int tau = tauMin; tau < tauMax; tau++) {
      if (d[tau] < 0.15) {
        while (tau + 1 < tauMax && d[tau + 1] < d[tau]) {
          tau++;
        }
        final a = d[tau - 1], b = d[tau], c = d[tau + 1];
        final den = a - 2 * b + c;
        final shift = den == 0 ? 0.0 : 0.5 * (a - c) / den;
        return _rate / (tau + shift);
      }
    }
    return null;
  }

  _Note _match(double f) {
    final c4 = _ref * math.pow(2, -0.75);
    final pos = 1200 * math.log(f / c4) / math.ln2;
    final offsets = [0.0, -_koron, _sori, -100.0, 100.0];
    _Note? best;
    for (int a = 0; a < offsets.length; a++) {
      if (_manual && a != _selAcc) continue;
      for (int n = 0; n < 7; n++) {
        if (_manual && n != _selName) continue;
        final t = _semis[n] * 100 + offsets[a];
        double diff = pos - t;
        diff -= 1200 * (diff / 1200).round();
        final octave = 4 + ((pos - diff - t) / 1200).round();
        if (best == null || diff.abs() < best.cents.abs() - 0.001) {
          final hz = c4 * math.pow(2, t / 1200 + octave - 4);
          best = _Note(n, a, octave, diff, hz.toDouble());
        }
      }
    }
    return best!;
  }

  // ---------- تنظیمات ----------
  void _settings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _panel,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (context, refresh) {
        void change(VoidCallback f) {
          setState(f);
          refresh(() {});
        }

        Widget slider(String title, double value, double min, double max,
            ValueChanged<double> set) {
          return Column(children: [
            Text('$title: ${value.round()}'),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: (v) => change(() => set(v)),
            ),
          ]);
        }

        Widget chips(List<String> items, int sel, ValueChanged<int> set) {
          return Wrap(spacing: 6, children: [
            for (int i = 0; i < items.length; i++)
              ChoiceChip(
                label: Text(items[i]),
                selected: sel == i,
                onSelected: (_) => change(() => set(i)),
              ),
          ]);
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              slider('فرکانس مرجع (Hz)', _ref, 415, 466,
                  (v) => _ref = v.roundToDouble()),
              slider('فاصله کرن (سنت)', _koron, 20, 80, (v) => _koron = v),
              slider('فاصله سری (سنت)', _sori, 20, 80, (v) => _sori = v),
              SwitchListTile(
                title: const Text('انتخاب دستی نت هدف'),
                value: _manual,
                onChanged: (v) => change(() => _manual = v),
              ),
              if (_manual) ...[
                chips(_names, _selName, (i) => _selName = i),
                chips(_accLong, _selAcc, (i) => _selAcc = i),
              ],
            ]),
          ),
        );
      }),
    );
  }

  // ---------- ظاهر ----------
  Widget _button(Widget child, VoidCallback onTap,
      {int flex = 1, bool active = false}) {
    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 52,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2C2B29), Color(0xFF151514)],
            ),
            border: Border.all(
                color: active ? _gold : Colors.white12, width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _text(String s, double size, [Color color = _gold]) => Text(s,
      style: TextStyle(
          color: color, fontSize: size, fontWeight: FontWeight.w600));

  @override
  Widget build(BuildContext context) {
    final note = _freq > 0 ? _match(_freq) : null;
    final cents = note?.cents ?? 0;
    final status = !_listening
        ? 'OFF'
        : _noisy
            ? 'NOISY'
            : note == null
                ? 'PLAY'
                : cents.abs() < 5
                    ? 'OK'
                    : cents < 0
                        ? 'LOW'
                        : 'HIGH';
    final seconds = _total ~/ _rate;
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              Row(children: [
                _button(const Icon(Icons.arrow_back, color: _gold),
                    () => Navigator.pop(context)),
                Expanded(
                    flex: 2, child: Center(child: _text('Tuner', 30))),
                _button(_text('● REC', 18), _soon),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _button(_text('♩=120', 22), _soon),
                _button(
                    const Icon(Icons.play_arrow, color: _gold, size: 34),
                    _soon),
                _button(
                    Icon(_listening ? Icons.mic : Icons.mic_off,
                        color: _gold, size: 30),
                    _toggle,
                    flex: 2,
                    active: _listening),
              ]),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: _panel,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: Row(children: [
                        _text('A4 = ${_ref.round()}Hz', 18),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.settings, color: _gold),
                          onPressed: _settings,
                        ),
                      ]),
                    ),
                    Expanded(flex: 5, child: _gauge(note, cents, status)),
                    const Divider(height: 1, color: _dark),
                    Expanded(flex: 4, child: _bigNote(note)),
                    const Divider(height: 1, color: _dark),
                    Expanded(
                      flex: 3,
                      child: CustomPaint(
                          size: Size.infinite,
                          painter: _GraphPainter(_graph)),
                    ),
                    const Divider(height: 1, color: _dark),
                    SizedBox(
                      height: 30,
                      width: double.infinity,
                      child: CustomPaint(painter: _LevelPainter(_levels)),
                    ),
                  ]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(children: [
                  const Icon(Icons.access_time, color: _gold, size: 18),
                  const SizedBox(width: 6),
                  _text(time, 18),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _gauge(_Note? note, double cents, String status) {
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      Widget badge(String s, double size) => Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _gold),
            ),
            child: _text(s, size),
          );
      return Stack(children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _GaugePainter(
              cents,
              note == null
                  ? ''
                  : '${_letters[note.name]}${note.octave} ${_accShort[note.acc]}: ${note.target.toStringAsFixed(1)}Hz',
            ),
          ),
        ),
        Positioned(left: w * 0.19, bottom: h * 0.06, child: badge(status, 15)),
        Positioned(
            right: w * 0.19,
            bottom: h * 0.06,
            child: badge(note == null ? '--¢' : '${cents.round()}¢', 24)),
      ]);
    });
  }

  Widget _bigNote(_Note? note) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: FittedBox(
        child: ShaderMask(
          shaderCallback: (rect) => _metal.createShader(rect),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _text(note == null ? '--' : _names[note.name], 110,
                Colors.white),
            if (note != null && note.acc != 0)
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 18),
                child: _text(_accShort[note.acc], 40, Colors.white),
              ),
          ]),
        ),
      ),
    );
  }
}

void _label(Canvas canvas, String s, Offset at, double size,
    [double angle = 0]) {
  final t = TextPainter(
    text: TextSpan(text: s, style: TextStyle(color: _gold, fontSize: size)),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(angle);
  t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
  canvas.restore();
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.cents, this.title);
  final double cents;
  final String title;

  static const double span = 64 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final center = Offset(size.width / 2, size.height - 4);
    final r = math.min(size.height - 14, size.width * 0.56);
    final circle = Rect.fromCircle(center: center, radius: r);
    Offset point(double c, double radius) {
      final a = c / 50 * span;
      return center + Offset(math.sin(a), -math.cos(a)) * radius;
    }

    canvas.drawArc(
        circle,
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..shader = _metal.createShader(circle));

    // سایه محدوده ۱۰± سنت
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.7),
        -math.pi / 2 - span / 5,
        span * 2 / 5,
        true,
        Paint()..color = _gold.withValues(alpha: 0.12));

    final tick = Paint()..color = _gold;
    for (int c = -50; c <= 50; c++) {
      final big = c % 10 == 0;
      tick.strokeWidth = big ? 2 : 0.8;
      canvas.drawLine(point(c.toDouble(), r * (big ? 0.73 : 0.77)),
          point(c.toDouble(), r * 0.83), tick);
      if (big) {
        _label(canvas, c > 0 ? '+$c' : '$c', point(c.toDouble(), r * 0.9),
            11, c / 50 * span);
      }
    }
    _label(canvas, title, Offset(center.dx, center.dy - r * 0.62), 14);

    final shown = cents.clamp(-50.0, 50.0).toDouble();
    canvas.drawLine(
        center,
        point(shown, r * 0.76),
        Paint()
          ..color = cents.abs() < 5 && title.isNotEmpty
              ? Colors.greenAccent
              : _light
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
    canvas.drawCircle(center, 10, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => true;
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.values);
  final List<double?> values;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double c) => size.height / 2 - c / 50 * size.height / 2;
    final grid = Paint()..color = _dark.withValues(alpha: 0.35);
    for (double x = 24; x < size.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (int c = -40; c <= 40; c += 10) {
      final dy = y(c.toDouble());
      canvas.drawLine(Offset(24, dy), Offset(size.width, dy), grid);
      if (c % 20 == 0) _label(canvas, '$c', Offset(12, dy), 9);
    }
    final path = Path();
    bool drawing = false;
    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) {
        drawing = false;
        continue;
      }
      final x = 24 + i * (size.width - 24) / 89;
      final dy = y(v.clamp(-48.0, 48.0).toDouble());
      if (drawing) {
        path.lineTo(x, dy);
      } else {
        path.moveTo(x, dy);
        drawing = true;
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = _light
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}

class _LevelPainter extends CustomPainter {
  _LevelPainter(this.levels);
  final List<double> levels;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Paint()
      ..color = _gold.withValues(alpha: 0.7)
      ..strokeWidth = 3;
    for (int i = 0; i < 70; i++) {
      final v = i < levels.length ? levels[i] : 0.0;
      final h = math.min(size.height - 6, 3 + v * 150);
      final x = (i + 0.5) * size.width / 70;
      canvas.drawLine(Offset(x, (size.height - h) / 2),
          Offset(x, (size.height + h) / 2), bar);
    }
  }

  @override
  bool shouldRepaint(_LevelPainter old) => true;
}
