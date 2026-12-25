import 'package:flutter/material.dart';

class TunerScreen extends StatefulWidget {
  const TunerScreen({super.key});

  @override
  State<TunerScreen> createState() => _TunerScreenState();
}

class _TunerScreenState extends State<TunerScreen> {
  static const Color gold = Color(0xFFE4BD75);
  static const Color background = Color(0xFF101010);
  static const Color cardColor = Color(0xFF202020);

  double referenceFreq = 440.0;
  double currentFreq = 0.0;
  double cents = 0.0;
  String detectedNote = '--';
  bool isListening = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: gold, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'تیونر سنتور',
            style: TextStyle(
              color: gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildFrequencyCard(),
                const SizedBox(height: 24),
                _buildNeedleCard(),
                const SizedBox(height: 24),
                _buildNoteCard(),
                const SizedBox(height: 24),
                _buildReferenceCard(),
                const SizedBox(height: 30),
                _buildStartButton(),
                const SizedBox(height: 20),
                const Text(
                  'کرن و سری با دقت موسیقایی پیاده‌سازی می‌شوند',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: gold.withOpacity(0.35), width: 1),
    );
  }

  Widget _buildFrequencyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Text(
            'فرکانس لحظه‌ای',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Text(
            currentFreq > 0 ? '${currentFreq.toStringAsFixed(1)} Hz' : '-- Hz',
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: gold,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeedleCard() {
    final double needleAngle = (cents.clamp(-50, 50) / 50) * 0.7;

    return Container(
      width: double.infinity,
      height: 180,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Text(
            'دقت کوک (Cent)',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 2,
                  height: 70,
                  color: gold.withOpacity(0.4),
                ),
                Transform.rotate(
                  angle: needleAngle,
                  child: Container(
                    width: 4,
                    height: 80,
                    decoration: BoxDecoration(
                      color: gold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            cents == 0
                ? '0 Cent'
                : '${cents > 0 ? '+' : ''}${cents.toStringAsFixed(1)} Cent',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: cents.abs() < 5 ? Colors.greenAccent : gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Text(
            'نت تشخیص داده شده',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Text(
            detectedNote,
            style: const TextStyle(
              color: gold,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'پشتیبانی از ♮ ♭ ♯ کرن سری',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          const Text(
            'فرکانس مرجع (A4)',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    if (referenceFreq > 430) referenceFreq -= 1;
                  });
                },
                icon: const Icon(Icons.remove_circle_outline, color: gold),
              ),
              Text(
                '${referenceFreq.toStringAsFixed(0)} Hz',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: gold,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    if (referenceFreq < 450) referenceFreq += 1;
                  });
                },
                icon: const Icon(Icons.add_circle_outline, color: gold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isListening ? Colors.redAccent : gold,
          foregroundColor: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
        onPressed: () {
          setState(() {
            isListening = !isListening;
            if (!isListening) {
              currentFreq = 0;
              cents = 0;
              detectedNote = '--';
            } else {
              // شبیه‌سازی موقت
              currentFreq = referenceFreq;
              cents = 2.3;
              detectedNote = 'A';
            }
          });
        },
        child: Text(
          isListening ? 'توقف تشخیص' : 'شروع تشخیص صدا',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
