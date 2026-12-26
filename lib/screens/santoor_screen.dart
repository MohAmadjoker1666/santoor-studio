import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _light = Color(0xFFFFE9B0);
const Color _panel = Color(0xFF1D1C1A);
const String _image = 'assets/images/IMG_20261226_131321.png';
const String _key = 'santoor_v1';

// خرک ۱ تا ۹ (از پایین به بالا)
const _solfege = ['می', 'فا', 'سل', 'لا', 'سی', 'دو', 'ر', 'می', 'فا'];
const _semis = [0, 1, 3, 5, 7, 8, 10, 12, 13];
const _accNames = ['بکار', 'کرن', 'سری', 'بمل', 'دیز'];
const _positions = ['سیم زرد', 'سیم سفید', 'پشت خرک'];

// هر کوک: زرد، سفید، پشت خرک  (n بکار، k کرن، b بمل، d دیز)
const Map<String, List<String>> _presets = {
  'شور': ['knnkbnkbn', 'knnkbnnbn', 'knnbbnnbn'],
  'نوا': ['knnkbnnbn', 'knnkbnkbn', 'knnbbnkbn'],
  'سه‌گاه': ['knnkbnkbn', 'knnkbnkbn', 'knnbbnkbn'],
  'همایون': ['nnnknnnbn', 'knnknnnbn', 'knnbnnnbn'],
  'چهارگاه': ['nnnknnkkd', 'nnnknnknn', 'nnnbnnknn'],
  'ماهور': ['nnnnbnnbn', 'nnnnbnkbn', 'nnnbbnkbn'],
  'راست‌پنجگاه': ['nnnnbnnbn', 'nnnnbnkbn', 'nnnbbnkbn'],
};

class _Voice {
  _Voice(this.data);
  final Float32List data;
  int pos = 0;
}

class SantoorScreen extends StatefulWidget {
  const SantoorScreen({super.key});

  @override
  State<SantoorScreen> createState() => _SantoorScreenState();
}

class _SantoorScreenState extends State<SantoorScreen> {
  static const int _rate = 44100;
  static const int _chunk = 1024;

  late final Future<void> _ready;
  late final AppLifecycleListener _life;
  final List<_Voice> _voices = [];
  final Map<int, Float32List> _cache = {};
  final Set<int> _lit = {};
  bool _running = false;
  int _warm = 0;

  String _preset = 'شور';
  double _ref = 440;
  double _koron = 50;
  double _sori = 50;
  bool _edit = false;
  bool _zoom = false;
  bool _upper = false;

  // [خرک][موقعیت]
  List<List<int>> _acc = List.generate(9, (_) => [0, 0, 0]);
  List<List<double>> _fine = List.generate(9, (_) => [0.0, 0.0, 0.0]);

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _applyPreset(_preset);
    _ready = _init();
    _life = AppLifecycleListener(onPause: _silence);
    _load();
  }

  Future<void> _init() async {
    await FlutterPcmSound.setLogLevel(LogLevel.error);
    await FlutterPcmSound.setup(sampleRate: _rate, channelCount: 1);
    await FlutterPcmSound.setFeedThreshold(_chunk);
    FlutterPcmSound.setFeedCallback(_onFeed);
  }

  @override
  void dispose() {
    _warm++;
    _voices.clear();
    _life.dispose();
    FlutterPcmSound.setFeedCallback(null);
    FlutterPcmSound.release();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  // ---------- ذخیره ----------
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text != null && mounted) {
        final j = jsonDecode(text) as Map<String, dynamic>;
        setState(() {
          _preset = j['preset'] as String;
          _ref = (j['ref'] as num).toDouble();
          _koron = (j['koron'] as num).toDouble();
          _sori = (j['sori'] as num).toDouble();
          _acc = (j['acc'] as List)
              .map((r) => List<int>.from(r as List))
              .toList();
          _fine = (j['fine'] as List)
              .map((r) =>
                  (r as List).map((v) => (v as num).toDouble()).toList())
              .toList();
        });
      }
    } catch (_) {}
    _prepare();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key,
        jsonEncode({
          'preset': _preset,
          'ref': _ref,
          'koron': _koron,
          'sori': _sori,
          'acc': _acc,
          'fine': _fine,
        }));
  }

  void _applyPreset(String name) {
    final rows = _presets[name]!;
    const codes = {'n': 0, 'k': 1, 's': 2, 'b': 3, 'd': 4};
    _preset = name;
    _acc = List.generate(
        9, (k) => List.generate(3, (p) => codes[rows[p][k]]!));
    _fine = List.generate(9, (_) => [0.0, 0.0, 0.0]);
  }

  // ---------- صدا ----------
  double _freq(int k, int p) {
    final offsets = [0.0, -_koron, _sori, -100.0, 100.0];
    final cents = -1700 +
        _semis[k] * 100 +
        1200 * p +
        offsets[_acc[k][p]] +
        _fine[k][p];
    return _ref * math.pow(2, cents / 1200);
  }

  Float32List _sample(double f) {
    return _cache.putIfAbsent((f * 100).round(), () {
      final seconds = f < 300 ? 2.4 : (f < 600 ? 2.0 : 1.5);
      final out = Float32List((_rate * seconds).round());
      for (int h = 1; h <= 6; h++) {
        if (f * h > 9000) break;
        final amp = 0.5 / math.pow(h, 1.1);
        final fall = math.exp(-(1.6 + 0.9 * h) / _rate);
        // دو سیم کمی ناهمکوک برای طنین سنتور
        for (final detune in [0.9993, 1.0007]) {
          final w = 2 * math.pi * f * h * detune / _rate;
          final c = 2 * math.cos(w);
          double y1 = 0, y2 = -math.sin(w), env = amp * 0.5;
          for (int i = 0; i < out.length; i++) {
            out[i] += y1 * env;
            final y = c * y1 - y2;
            y2 = y1;
            y1 = y;
            env *= fall;
          }
        }
      }
      final random = math.Random(1);
      for (int i = 0; i < 350; i++) {
        out[i] += (random.nextDouble() * 2 - 1) * 0.25 * (1 - i / 350);
      }
      for (int i = 0; i < 2000; i++) {
        out[out.length - 1 - i] *= i / 2000;
      }
      return out;
    });
  }

  // ساخت صداها از قبل تا هنگام زدن تأخیر نباشد
  Future<void> _prepare() async {
    final run = ++_warm;
    if (_cache.length > 80) _cache.clear();
    for (int p = 0; p < 3; p++) {
      for (int k = 0; k < 9; k++) {
        await Future.delayed(const Duration(milliseconds: 15));
        if (!mounted || run != _warm) return;
        _sample(_freq(k, p));
      }
    }
  }

  Future<void> _play(int k, int p) async {
    try {
      await _ready;
      if (!mounted) return;
      _voices.add(_Voice(_sample(_freq(k, p))));
      if (_voices.length > 14) _voices.removeAt(0);
      if (!_running) {
        _running = true;
        _onFeed(0);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطا در پخش صدا: $e')));
    }
  }

  void _onFeed(int remaining) {
    if (!mounted || _voices.isEmpty) {
      _running = false;
      return;
    }
    final mix = Float32List(_chunk);
    for (final v in _voices) {
      final n = math.min(_chunk, v.data.length - v.pos);
      for (int i = 0; i < n; i++) {
        mix[i] += v.data[v.pos + i];
      }
      v.pos += n;
    }
    _voices.removeWhere((v) => v.pos >= v.data.length);
    final out = Int16List(_chunk);
    for (int i = 0; i < _chunk; i++) {
      out[i] = ((mix[i] * 0.5).clamp(-1.0, 1.0) * 32767).round();
    }
    FlutterPcmSound.feed(PcmArrayInt16.fromList(out));
  }

  void _silence() {
    _voices.clear();
  }

  // ---------- لمس ----------
  void _hit(Offset at, Size size) {
    final row = (at.dy / (size.height / 9)).floor().clamp(0, 8);
    final x = at.dx / size.width;
    final k = 8 - row;
    final p = x < 0.212 ? 2 : (x < 0.575 ? 1 : 0);
    _play(k, p);
    final id = k * 3 + p;
    setState(() => _lit.add(id));
    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _lit.remove(id));
    });
    if (_edit) _editNote(k, p);
  }

  String _name(int k, int p) {
    final a = _acc[k][p];
    return a == 0 ? _solfege[k] : '${_solfege[k]} ${_accNames[a]}';
  }

  // ---------- تغییر دستی یک نت ----------
  void _editNote(int k, int p) {
    bool all = false;
    showModalBottomSheet(
      context: context,
      backgroundColor: _panel,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (context, refresh) {
        void change(VoidCallback action) {
          setState(action);
          refresh(() {});
        }

        final targets = all ? [0, 1, 2] : [p];
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('خرک ${k + 1} - ${_positions[p]}: ${_name(k, p)}  '
                  '(${_freq(k, p).toStringAsFixed(1)}Hz)',
                  style: const TextStyle(color: _gold, fontSize: 17)),
              Wrap(spacing: 6, children: [
                for (int a = 0; a < 5; a++)
                  ChoiceChip(
                    label: Text(_accNames[a]),
                    selected: _acc[k][p] == a,
                    onSelected: (_) => change(() {
                      for (final t in targets) {
                        _acc[k][t] = a;
                      }
                    }),
                  ),
              ]),
              Text('کوک ریز: ${_fine[k][p].round()} سنت'),
              Slider(
                value: _fine[k][p],
                min: -50,
                max: 50,
                divisions: 100,
                onChanged: (v) => change(() {
                  for (final t in targets) {
                    _fine[k][t] = v.roundToDouble();
                  }
                }),
              ),
              SwitchListTile(
                title: const Text('تغییر هر سه قسمت این خرک'),
                value: all,
                onChanged: (v) => refresh(() => all = v),
              ),
              TextButton(
                onPressed: () => _play(k, p),
                child: const Text('بشنو'),
              ),
            ]),
          ),
        );
      }),
    ).then((_) {
      _save();
      _prepare();
    });
  }

  // ---------- تنظیمات کلی ----------
  void _settings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _panel,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (context, refresh) {
        void change(VoidCallback action) {
          setState(action);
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
              onChanged: (v) => change(() => set(v.roundToDouble())),
            ),
          ]);
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('کوک دستگاه',
                  style: TextStyle(color: _gold, fontSize: 18)),
              Wrap(spacing: 6, children: [
                for (final name in _presets.keys)
                  ChoiceChip(
                    label: Text(name),
                    selected: _preset == name,
                    onSelected: (_) => change(() => _applyPreset(name)),
                  ),
              ]),
              slider('فرکانس مرجع (Hz)', _ref, 415, 466, (v) => _ref = v),
              slider('فاصله کرن (سنت)', _koron, 20, 80, (v) => _koron = v),
              slider('فاصله سری (سنت)', _sori, 20, 80, (v) => _sori = v),
            ]),
          ),
        );
      }),
    ).then((_) {
      _save();
      _prepare();
    });
  }

  Widget _button(IconData icon, String label, VoidCallback onTap,
      [bool active = false]) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          color: active ? _gold.withValues(alpha: 0.3) : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(children: [
              Icon(icon, color: _gold, textDirection: TextDirection.ltr),
              Text(label,
                  style: const TextStyle(color: _light, fontSize: 11)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _board(double width, double height) {
    final s = height / 679.5;
    final size = Size(width, height);
    const centers = [0.106, 0.39, 0.77];
    final order = [2, 1, 0];
    return Listener(
      onPointerDown: (e) => _hit(e.localPosition, size),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(children: [
          Positioned.fill(child: Container(color: const Color(0xFF4A1F14))),
          Positioned(
            left: 0,
            top: 22 * s,
            width: width,
            height: 664 * s,
            child: Image.asset(
              _image,
              fit: BoxFit.fill,
              errorBuilder: (context, error, stack) => const Center(
                child: Text('تصویر سنتور پیدا نشد'),
              ),
            ),
          ),
          for (int row = 0; row < 9; row++)
            for (int z = 0; z < 3; z++)
              Positioned(
                left: width * centers[z] - 45,
                top: row * height / 9,
                width: 90,
                height: height / 9,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _lit.contains((8 - row) * 3 + order[z])
                          ? _gold
                          : Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _name(8 - row, order[z]),
                      style: TextStyle(
                        fontSize: 12,
                        color: _lit.contains((8 - row) * 3 + order[z])
                            ? Colors.black
                            : _light,
                      ),
                    ),
                  ),
                ),
              ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Row(children: [
          Container(
            width: 56,
            color: _panel,
            child: Column(children: [
              _button(Icons.arrow_back, 'برگشت', () => Navigator.pop(context)),
              _button(Icons.tune, _preset, _settings),
              _button(Icons.edit, 'تغییر نت',
                  () => setState(() => _edit = !_edit), _edit),
              _button(_zoom ? Icons.zoom_out : Icons.zoom_in, 'بزرگ',
                  () => setState(() => _zoom = !_zoom), _zoom),
              if (_zoom)
                _button(
                    _upper ? Icons.arrow_downward : Icons.arrow_upward,
                    _upper ? 'بم‌ها' : 'زیرها',
                    () => setState(() => _upper = !_upper)),
              _button(Icons.volume_off, 'سکوت', _silence),
            ]),
          ),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final view = box.maxHeight;
              final height = _zoom ? view * 9 / 5 : view;
              final top = _zoom && !_upper ? view - height : 0.0;
              return ClipRect(
                child: Stack(children: [
                  Positioned(
                    left: 0,
                    top: top,
                    width: box.maxWidth,
                    height: height,
                    child: _board(box.maxWidth, height),
                  ),
                ]),
              );
            }),
          ),
        ]),
      ),
    );
  }
}
