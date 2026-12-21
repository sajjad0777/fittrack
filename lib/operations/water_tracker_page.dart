import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WaterTrackerPage extends StatefulWidget {
  const WaterTrackerPage({super.key});

  @override
  State<WaterTrackerPage> createState() => _WaterTrackerPageState();
}

class _WaterTrackerPageState extends State<WaterTrackerPage>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  int _currentMl = 0;
  int _goalMl = 2500;
  bool _isLoading = true;
  final _user = FirebaseAuth.instance.currentUser;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _blue = Color(0xFF4A90E2);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);

  final List<Map<String, dynamic>> _quickAdd = [
    {'label': 'Sip', 'ml': 100, 'icon': Icons.water_drop_outlined},
    {'label': 'Glass', 'ml': 250, 'icon': Icons.local_drink_outlined},
    {'label': 'Bottle', 'ml': 500, 'icon': Icons.water_outlined},
    {'label': 'Large', 'ml': 750, 'icon': Icons.sports_bar_outlined},
  ];

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _loadToday();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadToday() async {
    try {
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(_user!.uid);
      final results = await Future.wait([
        userRef.collection('water').doc(_todayKey).get(),
        userRef.get(),
      ]);
      final today = results[0].data();
      // The goal is kept on the user profile so it carries over to new days.
      final savedGoal = (results[1].data()?['waterGoal'] as num?)?.toInt();
      if (mounted) {
        setState(() {
          _currentMl = (today?['amount'] as num?)?.toInt() ?? 0;
          _goalMl =
              savedGoal ?? (today?['goal'] as num?)?.toInt() ?? _goalMl;
        });
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoading = false);
      _fadeController.forward();
    }
  }

  Future<void> _saveToday() async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .collection('water')
          .doc(_todayKey)
          .set({
        'amount': _currentMl,
        'goal': _goalMl,
        'date': _todayKey,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  void _addWater(int ml) {
    setState(() {
      _currentMl = (_currentMl + ml).clamp(0, _goalMl * 2);
    });
    _saveToday();
  }

  void _removeWater(int ml) {
    setState(() {
      _currentMl = (_currentMl - ml).clamp(0, _goalMl * 2);
    });
    _saveToday();
  }

  void _showGoalDialog() {
    final controller = TextEditingController(text: _goalMl.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Set Daily Goal',
            style: TextStyle(color: _white, fontSize: 17)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: _white),
          decoration: InputDecoration(
            hintText: 'e.g. 2500',
            hintStyle: const TextStyle(color: Color(0xFF444444)),
            suffixText: 'ml',
            suffixStyle: const TextStyle(color: _grey),
            filled: true,
            fillColor: const Color(0xFF252525),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _blue, width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _grey)),
          ),
          TextButton(
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                setState(() => _goalMl = val);
                _saveToday();
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(_user!.uid)
                    .set({'waterGoal': val}, SetOptions(merge: true))
                    .catchError((_) {});
              }
              Navigator.pop(context);
            },
            child: const Text('Save',
                style: TextStyle(color: _blue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  double get _progress =>
      _goalMl > 0 ? (_currentMl / _goalMl).clamp(0.0, 1.0) : 0;

  String get _statusMessage {
    if (_progress >= 1.0) return 'Daily goal reached! 🎉';
    final remaining = _goalMl - _currentMl;
    if (remaining <= 500) return 'Almost there! ${remaining}ml to go';
    return '${remaining}ml remaining today';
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
        title: const Text('Water Tracker',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: _showGoalDialog,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _blue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _blue.withValues(alpha: 0.3)),
              ),
              child: const Text('Goal',
                  style: TextStyle(
                      color: _blue, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _blue, strokeWidth: 2))
          : FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildWaterBottle(),
                    const SizedBox(height: 28),
                    _buildStatusCard(),
                    const SizedBox(height: 24),
                    _buildQuickAdd(),
                    const SizedBox(height: 24),
                    _buildUndoButton(),
                    const SizedBox(height: 24),
                    _buildTipsCard(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWaterBottle() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Today\'s Intake',
                      style: TextStyle(color: _grey, fontSize: 12.5)),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: _currentMl >= 1000
                              ? '${(_currentMl / 1000).toStringAsFixed(1)}L'
                              : '${_currentMl}ml',
                          style: const TextStyle(
                              color: _white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: ' / ${(_goalMl / 1000).toStringAsFixed(1)}L',
                          style: const TextStyle(color: _grey, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Water drop icon with fill
              SizedBox(
                width: 70,
                height: 90,
                child: CustomPaint(
                  painter: _WaterBottlePainter(
                    progress: _progress,
                    color: _blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 12,
              backgroundColor: const Color(0xFF2A2A2A),
              valueColor: AlwaysStoppedAnimation<Color>(
                _progress >= 1.0 ? _lime : _blue,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(_progress * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  color: _progress >= 1.0 ? _lime : _blue,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Goal: ${(_goalMl / 1000).toStringAsFixed(1)}L',
                style: const TextStyle(color: _grey, fontSize: 12.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final isGoalReached = _progress >= 1.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isGoalReached ? _lime.withValues(alpha: 0.08) : _blue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isGoalReached
                ? _lime.withValues(alpha: 0.3)
                : _blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isGoalReached
                ? Icons.emoji_events_outlined
                : Icons.water_drop_outlined,
            color: isGoalReached ? _lime : _blue,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: isGoalReached ? _lime : _white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAdd() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Add',
            style: TextStyle(
                color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          children: _quickAdd.map((item) {
            return Expanded(
              child: GestureDetector(
                onTap: () => _addWater(item['ml'] as int),
                child: Container(
                  margin:
                      EdgeInsets.only(right: item != _quickAdd.last ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _blue.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    children: [
                      Icon(item['icon'] as IconData, color: _blue, size: 24),
                      const SizedBox(height: 8),
                      Text('+${item['ml']}ml',
                          style: const TextStyle(
                              color: _white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(item['label'] as String,
                          style: const TextStyle(color: _grey, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUndoButton() {
    return GestureDetector(
      onTap: () => _removeWater(250),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.undo, color: _grey, size: 18),
            SizedBox(width: 8),
            Text('Remove 250ml', style: TextStyle(color: _grey, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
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
          const Row(
            children: [
              Icon(Icons.tips_and_updates_outlined, color: _blue, size: 18),
              SizedBox(width: 8),
              Text('Hydration Tips',
                  style: TextStyle(
                      color: _white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          _tip('Drink a glass of water right after waking up'),
          _tip('Sip water before, during, and after workouts'),
          _tip('Drink more on hot days or heavy training days'),
          _tip('Aim for 35–40ml per kg of body weight daily'),
        ],
      ),
    );
  }

  Widget _tip(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• ', style: TextStyle(color: _blue, fontSize: 14)),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: _grey, fontSize: 12.5, height: 1.5)),
            ),
          ],
        ),
      );
}

// ─── Water Bottle Painter ─────────────────────────────────────────────────

class _WaterBottlePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _WaterBottlePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outline
    final outlinePaint = Paint()
      ..color = const Color(0xFF2A2A2A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(w * 0.3, 0)
      ..lineTo(w * 0.7, 0)
      ..lineTo(w * 0.85, h * 0.12)
      ..lineTo(w * 0.85, h * 0.95)
      ..quadraticBezierTo(w * 0.85, h, w * 0.75, h)
      ..lineTo(w * 0.25, h)
      ..quadraticBezierTo(w * 0.15, h, w * 0.15, h * 0.95)
      ..lineTo(w * 0.15, h * 0.12)
      ..close();

    // Fill
    final fillHeight = h - (h * progress * 0.88);
    final fillPath = Path()
      ..moveTo(w * 0.15, fillHeight)
      ..lineTo(w * 0.85, fillHeight)
      ..lineTo(w * 0.85, h * 0.95)
      ..quadraticBezierTo(w * 0.85, h, w * 0.75, h)
      ..lineTo(w * 0.25, h)
      ..quadraticBezierTo(w * 0.15, h, w * 0.15, h * 0.95)
      ..close();

    canvas.clipPath(path);

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(path, outlinePaint);

    // Percentage text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${(progress * 100).toStringAsFixed(0)}%',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (w - textPainter.width) / 2,
        h * 0.45,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _WaterBottlePainter old) =>
      old.progress != progress;
}
