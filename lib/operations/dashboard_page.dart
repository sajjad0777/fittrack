import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:math';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _countController;
  late Animation<double> _fadeAnim;
  late Animation<double> _countAnim;

  int _totalWorkouts = 0;
  int _weeklyWorkouts = 0;
  int _totalSets = 0;
  Map<String, int> _muscleBreakdown = {};
  Map<String, int> _dayCounts = {};
  bool _isLoading = true;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  final _user = FirebaseAuth.instance.currentUser;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);

  final List<Map<String, String>> _quotes = [
    {
      'quote': 'The only bad workout is the one that didn\'t happen.',
      'author': 'Unknown'
    },
    {
      'quote': 'Push yourself because no one else is going to do it for you.',
      'author': 'Unknown'
    },
    {'quote': 'Success starts with self-discipline.', 'author': 'Unknown'},
    {
      'quote':
          'Your body can stand almost anything. It\'s your mind you have to convince.',
      'author': 'Unknown'
    },
    {
      'quote':
          'The pain you feel today will be the strength you feel tomorrow.',
      'author': 'Unknown'
    },
    {
      'quote': 'Don\'t stop when you\'re tired. Stop when you\'re done.',
      'author': 'Unknown'
    },
    {
      'quote': 'Wake up. Work out. Be patient. Look amazing.',
      'author': 'Unknown'
    },
    {'quote': 'Train insane or remain the same.', 'author': 'Unknown'},
    {'quote': 'Sweat is just fat crying.', 'author': 'Unknown'},
    {
      'quote':
          'You don\'t have to be great to start, but you have to start to be great.',
      'author': 'Zig Ziglar'
    },
  ];

  late Map<String, String> _todayQuote;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _countController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _countAnim =
        CurvedAnimation(parent: _countController, curve: Curves.easeOut);

    // Pick a quote based on day of year
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    _todayQuote = _quotes[dayOfYear % _quotes.length];

    _subscribe();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _fadeController.dispose();
    _countController.dispose();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>>? get _workoutsRef => _user == null
      ? null
      : FirebaseFirestore.instance
          .collection('users')
          .doc(_user.uid)
          .collection('workouts');

  void _subscribe() {
    final ref = _workoutsRef;
    if (ref == null) {
      setState(() => _isLoading = false);
      return;
    }
    // Live updates so the dashboard reflects workouts added, edited or
    // deleted on other tabs without a manual refresh.
    _subscription = ref.snapshots().listen(
      _applySnapshot,
      onError: (_) {
        if (mounted) setState(() => _isLoading = false);
      },
    );
  }

  Future<void> _loadStats() async {
    final ref = _workoutsRef;
    if (ref == null) return;
    try {
      _applySnapshot(await ref.get());
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  void _applySnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Start of the week: Monday at midnight.
    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final last7Start = today.subtract(const Duration(days: 6));

    int weekly = 0;
    int totalSets = 0;
    final breakdown = <String, int>{};
    final dayCounts = <String, int>{};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final ts = data['createdAt'];
      if (ts is Timestamp) {
        final date = ts.toDate();
        if (!date.isBefore(weekStart)) weekly++;
        if (!date.isBefore(last7Start)) {
          final key = _dayKey(date);
          dayCounts[key] = (dayCounts[key] ?? 0) + 1;
        }
      }
      totalSets += int.tryParse(data['sets']?.toString() ?? '0') ?? 0;
      final muscle = data['muscleGroup']?.toString() ?? 'Other';
      breakdown[muscle] = (breakdown[muscle] ?? 0) + 1;
    }

    if (!mounted) return;
    final firstLoad = _isLoading;
    setState(() {
      _totalWorkouts = snapshot.docs.length;
      _weeklyWorkouts = weekly;
      _totalSets = totalSets;
      _muscleBreakdown = breakdown;
      _dayCounts = dayCounts;
      _isLoading = false;
    });
    if (firstLoad) {
      _fadeController.forward();
      _countController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: _lime, strokeWidth: 2))
            : FadeTransition(
                opacity: _fadeAnim,
                child: RefreshIndicator(
                  color: _lime,
                  backgroundColor: _card,
                  onRefresh: _loadStats,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildQuoteCard(),
                        const SizedBox(height: 24),
                        _buildStatsRow(),
                        const SizedBox(height: 24),
                        _buildWeeklyProgress(),
                        const SizedBox(height: 24),
                        _buildMuscleChart(),
                        const SizedBox(height: 24),
                        _buildStreakCard(),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';
    final name = _user?.displayName?.split(' ').first ?? 'Athlete';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$greeting, $name 👋',
                  style: const TextStyle(color: _grey, fontSize: 14)),
              const SizedBox(height: 4),
              const Text('Dashboard',
                  style: TextStyle(
                      color: _white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: _lime,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: _lime.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ],
          ),
          child:
              const Icon(Icons.fitness_center, color: Colors.black, size: 24),
        ),
      ],
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_lime.withValues(alpha: 0.15), _lime.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _lime.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.format_quote, color: _lime, size: 18),
              SizedBox(width: 8),
              Text('Daily Motivation',
                  style: TextStyle(
                      color: _lime,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"${_todayQuote['quote']}"',
            style: const TextStyle(
                color: _white,
                fontSize: 14.5,
                height: 1.6,
                fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Text('— ${_todayQuote['author']}',
              style: const TextStyle(color: _grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(
                color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _AnimatedStatCard(
                animation: _countAnim,
                value: _totalWorkouts,
                label: 'Total\nWorkouts',
                icon: Icons.fitness_center,
                color: _lime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnimatedStatCard(
                animation: _countAnim,
                value: _weeklyWorkouts,
                label: 'This\nWeek',
                icon: Icons.calendar_today_outlined,
                color: const Color(0xFF4A90E2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnimatedStatCard(
                animation: _countAnim,
                value: _totalSets,
                label: 'Total\nSets',
                icon: Icons.repeat,
                color: const Color(0xFFFFB347),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeeklyProgress() {
    // Last 7 days workout count (only those days are in _dayCounts, so the
    // bars are scaled against the busiest of the visible days).
    return Builder(
      builder: (context) {
        final now = DateTime.now();
        final days = List.generate(7, (i) {
          final date = now.subtract(Duration(days: 6 - i));
          return date;
        });

        final dayCounts = _dayCounts;
        final maxCount = dayCounts.values.isEmpty
            ? 1
            : dayCounts.values.reduce((a, b) => a > b ? a : b);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Weekly Activity',
                  style: TextStyle(
                      color: _white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((date) {
                  final count = dayCounts[_dayKey(date)] ?? 0;
                  final isToday = _dayKey(date) == _dayKey(now);
                  final barHeight =
                      count == 0 ? 4.0 : (count / maxCount) * 60.0;

                  return Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOut,
                        width: 28,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: count > 0
                              ? (isToday ? _lime : _lime.withValues(alpha: 0.5))
                              : const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dayLabel(date.weekday),
                        style: TextStyle(
                          color: isToday ? _lime : _grey,
                          fontSize: 11,
                          fontWeight:
                              isToday ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  String _dayLabel(int weekday) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return days[weekday - 1];
  }

  Widget _buildMuscleChart() {
    if (_muscleBreakdown.isEmpty) return const SizedBox.shrink();

    final total = _muscleBreakdown.values.fold(0, (a, b) => a + b);
    final colors = [
      _lime,
      const Color(0xFF4A90E2),
      const Color(0xFFFFB347),
      const Color(0xFFFF6B6B),
      const Color(0xFF9B4AE2),
      const Color(0xFF4AE2C4),
      const Color(0xFFE2C44A),
    ];

    final entries = _muscleBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Muscle Group Breakdown',
              style: TextStyle(
                  color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            children: [
              // Donut chart
              SizedBox(
                width: 100,
                height: 100,
                child: CustomPaint(
                  painter: _DonutChartPainter(
                    data: _muscleBreakdown,
                    colors: colors,
                    total: total,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(total.toString(),
                            style: const TextStyle(
                                color: _white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const Text('total',
                            style: TextStyle(color: _grey, fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              // Legend
              Expanded(
                child: Column(
                  children: entries.take(5).toList().asMap().entries.map((e) {
                    final color = colors[e.key % colors.length];
                    final pct =
                        ((e.value.value / total) * 100).toStringAsFixed(0);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(e.value.key,
                                style: const TextStyle(
                                    color: _white, fontSize: 12.5)),
                          ),
                          Text('$pct%',
                              style: TextStyle(
                                  color: color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFB347).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.local_fire_department,
                color: Color(0xFFFFB347), size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Keep it up!',
                    style: TextStyle(
                        color: _white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  _weeklyWorkouts > 0
                      ? 'You\'ve logged $_weeklyWorkouts workout${_weeklyWorkouts > 1 ? 's' : ''} this week. Stay consistent!'
                      : 'No workouts logged this week yet. Let\'s go!',
                  style: const TextStyle(
                      color: _grey, fontSize: 12.5, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Animated Stat Card ───────────────────────────────────────────────────

class _AnimatedStatCard extends StatelessWidget {
  final Animation<double> animation;
  final int value;
  final String label;
  final IconData icon;
  final Color color;

  const _AnimatedStatCard({
    required this.animation,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _grey = Color(0xFF888888);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final displayed = (animation.value * value).round();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 10),
              Text(displayed.toString(),
                  style: TextStyle(
                      color: color, fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label,
                  style:
                      const TextStyle(color: _grey, fontSize: 11, height: 1.4)),
            ],
          ),
        );
      },
    );
  }
}

// ─── Donut Chart Painter ──────────────────────────────────────────────────

class _DonutChartPainter extends CustomPainter {
  final Map<String, int> data;
  final List<Color> colors;
  final int total;

  _DonutChartPainter(
      {required this.data, required this.colors, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 14.0;
    double startAngle = -pi / 2;

    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (int i = 0; i < entries.length; i++) {
      final sweep = (entries[i].value / total) * 2 * pi;
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + 0.05,
        sweep - 0.1,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => true;
}
