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
  int? _oddByte;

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
      _message('خطا در میکروفون: $e'
