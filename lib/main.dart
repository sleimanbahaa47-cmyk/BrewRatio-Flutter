import 'package:flutter/material.dart';
import 'brew_calculator.dart';

const _teal = Color(0xFF0F766E);
const _tealSoft = Color(0xFFE3F2F0);
const _ink = Color(0xFF171A19);
const _bg = Color(0xFFF7F7F7);
const _line = Color(0xFFE5E7EB);
const _muted = Color(0xFF5B6360);

void main() => runApp(const BrewRatioApp());

class BrewRatioApp extends StatelessWidget {
  const BrewRatioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrewRatio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _teal),
        scaffoldBackgroundColor: _bg,
        sliderTheme: const SliderThemeData(
          activeTrackColor: _teal,
          thumbColor: _teal,
          inactiveTrackColor: _line,
          trackHeight: 5,
        ),
      ),
      home: const BrewHome(),
    );
  }
}

class BrewHome extends StatefulWidget {
  const BrewHome({super.key});

  @override
  State<BrewHome> createState() => _BrewHomeState();
}

class _BrewHomeState extends State<BrewHome> {
  BrewMethod _method = BrewMethod.v60;
  double _volume = BrewCalculator.defaultVolume(BrewMethod.v60);
  double _strength = 0.5;

  @override
  Widget build(BuildContext context) {
    final r = BrewCalculator.calculate(
      method: _method,
      volumeMl: _volume,
      strength: _strength,
    );

    return Scaffold(
      body: Column(
        children: [
          _header(),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _card(child: _methodSelector()),
                    const SizedBox(height: 12),
                    _card(child: _sliders()),
                    const SizedBox(height: 12),
                    _ratioBanner(r.ratio),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(children: [
                              Expanded(
                                child: _stat(Icons.coffee_outlined, 'Coffee',
                                    '${r.coffeeGrams.toStringAsFixed(1)} g'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _stat(Icons.water_drop_outlined, 'Water',
                                    '${r.waterMl.round()} ml'),
                              ),
                            ]),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: Row(children: [
                              Expanded(
                                child: _stat(Icons.local_florist_outlined, 'Bloom',
                                    '${r.bloomMl.round()} ml'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _stat(Icons.thermostat, 'Temperature',
                                    '${r.tempC} °C'),
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Header ----------
  Widget _header() {
    return Container(
      width: double.infinity,
      color: _ink,
      child: SafeArea(
        bottom: false,
        child: const Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BREWRATIO',
                style: TextStyle(
                  color: Color(0xFF14B8A6),
                  fontSize: 12,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Perfect coffee ratios',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Method selector ----------
  Widget _methodSelector() {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<BrewMethod>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: _tealSoft,
          selectedForegroundColor: _teal,
          foregroundColor: _muted,
          side: const BorderSide(color: _line),
          minimumSize: const Size.fromHeight(48),
        ),
        segments: [
          for (final m in BrewMethod.values)
            ButtonSegment(
              value: m,
              label: Text(BrewCalculator.label(m)),
            ),
        ],
        selected: {_method},
        onSelectionChanged: (s) {
          setState(() {
            _method = s.first;
            _volume = BrewCalculator.defaultVolume(_method);
          });
        },
      ),
    );
  }

  // ---------- Sliders ----------
  Widget _sliders() {
    final min = BrewCalculator.minVolume(_method);
    final max = BrewCalculator.maxVolume(_method);
    return Column(
      children: [
        _sliderLabel(Icons.local_cafe_outlined, 'Cup volume',
            '${_volume.round()} ml'),
        Slider(
          value: _volume.clamp(min, max),
          min: min,
          max: max,
          onChanged: (v) => setState(() => _volume = v),
        ),
        const SizedBox(height: 4),
        _sliderLabel(Icons.tune, 'Roast strength',
            '${(_strength * 100).round()}%'),
        Slider(
          value: _strength,
          min: 0,
          max: 1,
          onChanged: (v) => setState(() => _strength = v),
        ),
      ],
    );
  }

  Widget _sliderLabel(IconData icon, String label, String value) {
    return Row(
      children: [
        _iconBox(icon, 32),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: _ink)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: _teal)),
      ],
    );
  }

  // ---------- Ratio banner ----------
  Widget _ratioBanner(double ratio) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: _teal,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'LIVE RATIO',
            style: TextStyle(
              color: Color(0xFFB2DFDB),
              fontSize: 13,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '1 : ${ratio.toStringAsFixed(1)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Result tile ----------
  Widget _stat(IconData icon, String label, String value) {
    return _card(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _iconBox(icon, 40),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: _ink)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(fontSize: 14, color: _muted)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Shared pieces ----------
  Widget _iconBox(IconData icon, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _tealSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: _teal, size: size * 0.55),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _line),
      ),
      child: child,
    );
  }
}