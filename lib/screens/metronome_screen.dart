import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';

const Color _gold = Color(0xFFE4BD75);
const Color _light = Color(0xFFFFE9B0);
const Color _dark = Color(0xFF8C6A2F);
const Color _bg = Color(0xFF151515);
const Color _panel = Color(0xFF1D1C1A);

// 0 = سکوت، 1 = دم، 2 = تک، 3 = ریز
const _hitNames = ['—', 'دُم', 'تَک', 'ریز'];

class _Rhythm {
  const _Rhythm(this.name, this.per, this.cells);
  final String name;
  final int per; // تعداد خانه در هر ضرب
  final List<int> cells;
}

const List<_Rhythm> _rhythms = [
  _Rhythm('دوضربی 2/4', 2, [1, 3, 2, 3]),
  _Rhythm('سه‌ضربی 3/4', 2, [1, 3, 2, 3, 2, 3]),
  _Rhythm('چهارضربی 4/4', 2, [1, 3, 2, 3, 1, 3, 2, 3]),
  _Rhythm('رنگ 6/8', 3, [1, 3, 2, 1, 2, 3]),
  _Rhythm('پیش‌درآمد 6/4', 2, [1, 3, 3, 3, 2, 3, 1, 3, 1, 3, 2, 3]),
  _Rhythm('چهارمضراب 6/16', 3, [1, 3, 3, 2, 3, 3]),
  _Rhythm('چهارمضراب 12/16', 2, [1, 3, 2, 3, 2, 3, 1, 3, 3, 2, 3, 3]),
  _Rhythm('لنگ 5/8 (2+3)', 2, [1, 3, 2, 3, 3]),
  _Rhythm('لنگ 5/8 (3+2)', 2, [1, 3, 3, 2, 3]),
  _Rhythm('لنگ 7/8 (3+2+2)', 2, [1, 3, 3, 2, 3, 2, 3]),
  _Rhythm('لنگ 7/8 (2+2+3)', 2, [1, 3, 2, 3, 2, 3, 3]),
  _Rhythm('ده‌ضربی 10/8', 2, [1, 3, 3, 2, 3, 1, 3, 2, 3, 3]),
  _Rhythm('ضرب دلخواه', 2, [1, 3, 3, 3, 2, 3, 3, 3]),
];

class MetronomeScreen extends StatefulWidget {
  const MetronomeScreen({super.key});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> {
  static const int _rate = 44100;
  static const int _chunk = 4410;

  late final Future<void> _ready;
  late final AppLifecycleListener _life;
  late final List<Int16List> _sounds;
  final Stopwatch _clock = Stopwatch();
  final List<List<int>> _marks = [];
  Timer? _timer;

  int _index = 0;
  List<int> _cells = List.of(_rhythms[0].cells);
  double _bpm = 90;
  bool _playing = false;

  int _fed = 0;
  int _played = 0;
  int _step = 0;
  int _current = -1;
  double _nextStep = 0;
  Int16List? _voice;
  int _voicePos = 0;

  @override
  void initState() {
    super.initState();
    _sounds = [
      Int16List(0),
      _make(110, 0.05, 0.0, 0.95),
      _make(750, 0.018, 0.45, 0.75),
      _make(1300, 0.008, 0.3, 0.35),
    ];
    _ready = _init();
    _life = AppLifecycleListener(onPause: _stop);
  }

  Future<void> _init() async {
    await FlutterPcmSound.setLogLevel(LogLevel.error);
    await FlutterPcmSound.setup(sampleRate: _rate, channelCount: 1);
    await FlutterPcmSound.setFeedThreshold(_chunk);
    FlutterPcmSound.setFeedCallback(_onFeed);
  }

  @override
  void dispose() {
    _playing = false;
    _timer?.cancel();
    _life.dispose();
    FlutterPcmSound.setFeedCallback(null);
    FlutterPcmSound.release();
    super.dispose();
  }

  // ساخت صدای تنبک
  Int16List _make(double freq, double decay, double noise, double vol) {
    final random = math.Random(1);
    final out = Int16List(_rate * 12 ~/ 100);
    for (int i = 0; i < out.length; i++) {
      final t = i / _rate;
      final tone = math.sin(2 * math.pi * freq * t);
      final hiss = random.nextDouble() * 2 - 1;
      final v = (tone * (1 - noise) + hiss * noise) *
          math.exp(-t / decay) *
          vol;
      out[i] = (v * 32000).round();
    }
    return out;
  }

  void _onFeed(int remaining) {
    if (!_playing) return;
    _played = _fed - remaining;
    _clock
      ..reset()
      ..start();
    final out = Int16List(_chunk);
    for (int i = 0; i < _chunk; i++) {
      if (_fed + i >= _nextStep) {
        final index = _step % _cells.length;
        _voice = _sounds[_cells[index]];
        _voicePos = 0;
        _marks.add([_fed + i, index]);
        _step = index + 1;
        _nextStep += _rate * 60 / (_bpm * _rhythms[_index].per);
      }
      final voice = _voice;
      if (voice != null && _voicePos < voice.length) {
        out[i] = voice[_voicePos++];
      }
    }
    _fed += _chunk;
    FlutterPcmSound.feed(PcmArrayInt16.fromList(out));
  }

  Future<void> _toggle() async {
    if (_playing) {
      _stop();
      return;
    }
    try {
      await _ready;
      if (!mounted || _playing) return;
      _fed = 0;
      _played = 0;
      _step = 0;
      _nextStep = 0;
      _voice = null;
      _marks.clear();
      setState(() => _playing = true);
      _timer = Timer.periodic(const Duration(milliseconds: 30), _tick);
      _onFeed(0);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطا در پخش صدا: $e')));
    }
  }

  void _stop() {
    if (!_playing) return;
    _timer?.cancel();
    _clock.stop();
    _marks.clear();
    if (!mounted) return;
    setState(() {
      _playing = false;
      _current = -1;
    });
  }

  void _tick(Timer timer) {
    final pos = _played + _clock.elapsedMicroseconds * _rate ~/ 1000000;
    int? next;
    while (_marks.isNotEmpty && _marks.first[0] <= pos) {
      next = _marks.removeAt(0)[1];
    }
    if (next != null && mounted) setState(() => _current = next!);
  }

  void _setBpm(double v) {
    setState(() => _bpm = v.clamp(20.0, 300.0).roundToDouble());
  }

  void _choose(int i) {
    setState(() {
      _index = i;
      _cells = List.of(_rhythms[i].cells);
      _step = 0;
      _current = -1;
      _marks.clear();
    });
  }

  void _resize(int delta) {
    final length = _cells.length + delta;
    if (length < 2 || length > 24) return;
    setState(() {
      if (delta > 0) {
        _cells.add(3);
      } else {
        _cells.removeLast();
      }
      _current = -1;
      _marks.clear();
    });
  }

  Widget _text(String s, double size, [Color color = _gold]) => Text(s,
      style: TextStyle(
          color: color, fontSize: size, fontWeight: FontWeight.w600));

  Widget _round(IconData icon, VoidCallback onTap) => IconButton(
        iconSize: 34,
        icon: Icon(icon, color: _gold),
        onPressed: onTap,
      );

  Widget _cell(int i) {
    final hit = _cells[i];
    final active = i == _current;
    return GestureDetector(
      onTap: () => setState(() => _cells[i] = (hit + 1) % 4),
      child: Container(
        width: 48,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? _gold
              : hit == 1
                  ? _dark.withValues(alpha: 0.55)
                  : Colors.black45,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? _light : _dark, width: 1.5),
        ),
        child: _text(_hitNames[hit], 17, active ? _bg : _light),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              SizedBox(
                  height: 56, child: Center(child: _text('Metronome', 32))),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: _panel,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: ListView(padding: const EdgeInsets.all(12), children: [
                    DropdownButton<int>(
                      value: _index,
                      isExpanded: true,
                      dropdownColor: _panel,
                      iconEnabledColor: _gold,
                      items: [
                        for (int i = 0; i < _rhythms.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Center(child: _text(_rhythms[i].name, 18)),
                          ),
                      ],
                      onChanged: (i) {
                        if (i != null) _choose(i);
                      },
                    ),
                    Center(child: _text('${_bpm.round()}', 96, _light)),
                    Center(child: _text('ضرب در دقیقه', 14)),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _round(Icons.keyboard_double_arrow_left,
                              () => _setBpm(_bpm - 10)),
                          _round(Icons.remove_circle_outline,
                              () => _setBpm(_bpm - 1)),
                          _round(Icons.add_circle_outline,
                              () => _setBpm(_bpm + 1)),
                          _round(Icons.keyboard_double_arrow_right,
                              () => _setBpm(_bpm + 10)),
                        ]),
                    Slider(
                      value: _bpm,
                      min: 20,
                      max: 300,
                      activeColor: _gold,
                      onChanged: _setBpm,
                    ),
                    const Divider(color: _dark),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (int i = 0; i < _cells.length; i++) _cell(i),
                      ],
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _round(Icons.remove, () => _resize(-1)),
                          _text('${_cells.length} خانه', 15),
                          _round(Icons.add, () => _resize(1)),
                        ]),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _toggle,
                child: Container(
                  width: 150,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_gold, Color(0xFFB08D50)],
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: _light, width: 1.5),
                  ),
                  child: _text(_playing ? 'توقف' : 'شروع', 22, _bg),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
