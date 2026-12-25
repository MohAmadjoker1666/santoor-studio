import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _bg = Color(0xFF101010);
const Color _card = Color(0xFF202020);

const _names = ['دو', 'ر', 'می', 'فا', 'سل', 'لا', 'سی'];
const _semis = [0, 2, 4, 5, 7, 9, 11];
const _accNames = ['♮ بکار', 'کرن', 'سری', '♭ بمل', '♯ دیز'];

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
  final List<double> _history = [];
  int? _oddByte;

  bool _listening = false;
  bool _busy = false;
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
  }

  @override
  void dispose() {
    _life.dispose();
    _sub?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_busy) return;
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
    _history.clear();
    _oddByte = null;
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
      _freq = 0;
    });
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _onData(Uint8List chunk) {
    final bytes = Uint8List.fromList(
        [if (_oddByte != null) _oddByte!, ...chunk]);
    _oddByte = bytes.length.isOdd ? bytes.last : null;
    final data = ByteData.sublistView(bytes);
    for (int i = 0; i + 1 < bytes.length; i += 2) {
      _samples.add(data.getInt16(i, Endian.little) / 32768.0);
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
    // صدای خیلی ضعیف: آخرین نتیجه روی صفحه می‌ماند
    if (math.sqrt(energy / x.length) < 0.005) return;

    final f = _yin(x);
    if (f == null) return;

    if (_history.isNotEmpty &&
        (1200 * math.log(f / _history.last) / math.ln2).abs() > 80) {
      _history.clear();
    }
    _history.add(f);
    if (_history.length > 5) _history.removeAt(0);
    final sorted = [..._history]..sort();
    if (mounted) setState(() => _freq = sorted[sorted.length ~/ 2]);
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

  Widget _box(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _gold.withValues(alpha: 0.35)),
        ),
        child: child,
      );

  Widget _chips(List<String> items, int selected, ValueChanged<int> onTap) {
    return Wrap(
      spacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (int i = 0; i < items.length; i++)
          ChoiceChip(
            label: Text(items[i]),
            selected: selected == i,
            showCheckmark: false,
            selectedColor: _gold,
            labelStyle:
                TextStyle(color: selected == i ? _bg : Colors.white70),
            onSelected: (_) => onTap(i),
          ),
      ],
    );
  }

  Widget _slider(String title, double value, ValueChanged<double> onChanged) {
    return Column(
      children: [
        Text('$title: ${value.round()} سنت'),
        Slider(
          min: 20,
          max: 80,
          divisions: 60,
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = _freq > 0 ? _match(_freq) : null;
    final cents = note?.cents ?? 0;
    final good = note != null && cents.abs() < 5;
    final color = good ? Colors.greenAccent : _gold;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(title: const Text('تیونر سنتور')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _box(Column(
              children: [
                Text(
                  note == null
                      ? '--'
                      : '${_names[note.name]} ${_accNames[note.acc]}',
                  style: TextStyle(
                      color: color,
                      fontSize: 34,
                      fontWeight: FontWeight.bold),
                ),
                Text(note == null ? '' : 'اکتاو ${note.octave}'),
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: CustomPaint(painter: _GaugePainter(cents, color)),
                ),
                Text(
                  note == null
                      ? '-- Cent'
                      : '${cents > 0 ? '+' : ''}${cents.toStringAsFixed(1)} Cent',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: color, fontSize: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  note == null
                      ? '-- Hz'
                      : '${_freq.toStringAsFixed(1)} Hz  →  ${note.target.toStringAsFixed(1)} Hz',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: Colors.white60),
                ),
              ],
            )),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _toggle,
                child: Text(_listening ? 'توقف تشخیص' : 'شروع تشخیص صدا'),
              ),
            ),
            const SizedBox(height: 14),
            _box(Column(
              children: [
                const Text('فرکانس مرجع (لا)'),
                Row(
                  textDirection: TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => setState(
                          () => _ref = math.max(415, _ref - 1)),
                    ),
                    Text('${_ref.round()} Hz',
                        style:
                            const TextStyle(color: _gold, fontSize: 26)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => setState(
                          () => _ref = math.min(466, _ref + 1)),
                    ),
                  ],
                ),
              ],
            )),
            _box(Column(
              children: [
                SwitchListTile(
                  title: const Text('انتخاب دستی نت هدف'),
                  value: _manual,
                  onChanged: (v) => setState(() => _manual = v),
                ),
                if (_manual) ...[
                  _chips(_names, _selName,
                      (i) => setState(() => _selName = i)),
                  _chips(_accNames, _selAcc,
                      (i) => setState(() => _selAcc = i)),
                ],
              ],
            )),
            _box(Column(
              children: [
                _slider('فاصله کرن', _koron,
                    (v) => setState(() => _koron = v)),
                _slider('فاصله سری', _sori,
                    (v) => setState(() => _sori = v)),
              ],
            )),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.cents, this.color);
  final double cents;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 16);
    final r = math.min(size.width / 2 - 24, size.height - 40);

    Offset point(double c, double radius) {
      final angle = -math.pi / 2 + (c / 50) * (math.pi / 3);
      return center + Offset(math.cos(angle), math.sin(angle)) * radius;
    }

    final line = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawArc(Rect.fromCircle(center: center, radius: r),
        -math.pi * 5 / 6, math.pi * 2 / 3, false, line);

    for (int c = -50; c <= 50; c += 5) {
      final big = c % 25 == 0;
      canvas.drawLine(point(c.toDouble(), r - (big ? 16 : 8)),
          point(c.toDouble(), r), line);
      if (big) {
        final text = TextPainter(
          text: TextSpan(
            text: c > 0 ? '+$c' : '$c',
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(canvas,
            point(c.toDouble(), r + 14) -
                Offset(text.width / 2, text.height / 2));
      }
    }

    final needle = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        center, point(cents.clamp(-50.0, 50.0).toDouble(), r - 20), needle);
    canvas.drawCircle(center, 8, needle);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.cents != cents || old.color != color;
}
