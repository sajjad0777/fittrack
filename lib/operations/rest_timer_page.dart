import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class RestTimerPage extends StatefulWidget {
  const RestTimerPage({super.key});

  @override
  State<RestTimerPage> createState() => _RestTimerPageState();
}

class _RestTimerPageState extends State<RestTimerPage>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  Timer? _timer;
  int _selectedSeconds = 60;
  int _remainingSeconds = 60;
  bool _isRunning = false;
  bool _isFinished = false;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);

  final List<Map<String, dynamic>> _presets = [
    {'label': '30s', 'seconds': 30},
    {'label': '45s', 'seconds': 45},
    {'label': '60s', 'seconds': 60},
    {'label': '90s', 'seconds': 90},
    {'label': '2m', 'seconds': 120},
    {'label': '3m', 'seconds': 180},
  ];

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _selectedSeconds),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ringController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _isFinished = false;
    });
    _ringController.duration = Duration(seconds: _selectedSeconds);
    _ringController.forward(from: 1 - (_remainingSeconds / _selectedSeconds));

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isFinished = true;
        });
        _ringController.stop();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _ringController.stop();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    _ringController.reset();
    setState(() {
      _remainingSeconds = _selectedSeconds;
      _isRunning = false;
      _isFinished = false;
    });
  }

  void _selectPreset(int seconds) {
    _timer?.cancel();
    _ringController.reset();
    setState(() {
      _selectedSeconds = seconds;
      _remainingSeconds = seconds;
      _isRunning = false;
      _isFinished = false;
    });
  }

  String get _timeDisplay {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _progress =>
      _selectedSeconds > 0 ? _remainingSeconds / _selectedSeconds : 0;

  Color get _progressColor {
    if (_isFinished) return _red;
    if (_progress > 0.5) return _lime;
    if (_progress > 0.25) return const Color(0xFFFFB347);
    return _red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child:
                const Icon(Icons.arrow_back_ios_new, color: _white, size: 16),
          ),
        ),
        title: const Text('Rest Timer',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Preset buttons
            _buildPresets(),
            const SizedBox(height: 40),
            // Timer ring
            _buildTimerRing(),
            const SizedBox(height: 40),
            // Controls
            _buildControls(),
            const SizedBox(height: 32),
            // Info cards
            _buildInfoCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildPresets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Presets',
            style: TextStyle(
                color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _presets.map((p) {
            final selected = _selectedSeconds == p['seconds'];
            return GestureDetector(
              onTap: () => _selectPreset(p['seconds'] as int),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 52,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? _lime : _card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selected ? _lime : _border),
                ),
                child: Center(
                  child: Text(p['label'] as String,
                      style: TextStyle(
                          color: selected ? Colors.black : _grey,
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal)),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimerRing() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, child) => Transform.scale(
        scale: (_isFinished) ? _pulseAnim.value : 1.0,
        child: child,
      ),
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background ring
            const SizedBox(
              width: 220,
              height: 220,
              child: CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 14,
                color: Color(0xFF2A2A2A),
              ),
            ),
            // Progress ring
            SizedBox(
              width: 220,
              height: 220,
              child: AnimatedBuilder(
                animation: _ringController,
                builder: (_, __) => CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 14,
                  strokeCap: StrokeCap.round,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(_progressColor),
                ),
              ),
            ),
            // Center content
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isFinished)
                  const Icon(Icons.check_circle, color: _lime, size: 36)
                else
                  Text(
                    _timeDisplay,
                    style: TextStyle(
                      color: _isFinished ? _lime : _white,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -2,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  _isFinished
                      ? 'Rest Complete!'
                      : _isRunning
                          ? 'Resting...'
                          : 'Ready',
                  style: TextStyle(
                    color: _isFinished ? _lime : _grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Reset button
        GestureDetector(
          onTap: _resetTimer,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _card,
              shape: BoxShape.circle,
              border: Border.all(color: _border),
            ),
            child: const Icon(Icons.replay, color: _grey, size: 24),
          ),
        ),
        const SizedBox(width: 24),
        // Main play/pause button
        GestureDetector(
          onTap: _isRunning ? _pauseTimer : _startTimer,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _isRunning ? const Color(0xFF2A2A2A) : _lime,
              shape: BoxShape.circle,
              boxShadow: _isRunning
                  ? []
                  : [
                      BoxShadow(
                          color: _lime.withValues(alpha: 0.4),
                          blurRadius: 20,
                          spreadRadius: 2)
                    ],
            ),
            child: Icon(
              _isRunning ? Icons.pause : Icons.play_arrow,
              color: _isRunning ? _white : Colors.black,
              size: 36,
            ),
          ),
        ),
        const SizedBox(width: 24),
        // Add 15s button
        GestureDetector(
          onTap: () {
            setState(() {
              _remainingSeconds += 15;
              _selectedSeconds = max(_selectedSeconds, _remainingSeconds);
            });
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _card,
              shape: BoxShape.circle,
              border: Border.all(color: _border),
            ),
            child: const Center(
              child: Text('+15s',
                  style: TextStyle(
                      color: _grey,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCards() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rest Time Guidelines',
              style: TextStyle(
                  color: _white, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          _infoRow('30–45 sec', 'Endurance / light sets', _lime),
          _infoRow('60–90 sec', 'Hypertrophy / moderate weight',
              const Color(0xFF4A90E2)),
          _infoRow('2–3 min', 'Strength / heavy compound lifts',
              const Color(0xFFFFB347)),
          _infoRow('3–5 min', 'Max strength / powerlifting', _red),
        ],
      ),
    );
  }

  Widget _infoRow(String time, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Text(time,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
              child: Text(desc,
                  style: const TextStyle(color: _grey, fontSize: 12.5))),
        ],
      ),
    );
  }
}
