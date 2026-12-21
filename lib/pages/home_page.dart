import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../operations/dashboard_page.dart';
import 'profile_page.dart';
import '../operations/add_workout_page.dart';
import '../operations/edit_workout_page.dart';
import '../operations/bmi_calculator.dart';
import '../operations/rest_timer_page.dart';
import '../operations/water_tracker_page.dart';
import '../operations/calorie_calculator_page.dart';
import '../operations/personal_records_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const Color _bg = Color(0xFF141414);
  static const Color _border = Color(0xFF1E1E1E);

  final List<Widget> _pages = const [
    DashboardPage(),
    _WorkoutTab(),
    _ToolsTab(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          border: Border(top: BorderSide(color: _border, width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                  label: 'Dashboard',
                  selected: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.fitness_center_outlined,
                  activeIcon: Icons.fitness_center,
                  label: 'Workouts',
                  selected: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _NavItem(
                  icon: Icons.apps_outlined,
                  activeIcon: Icons.apps,
                  label: 'Tools',
                  selected: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _NavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profile',
                  selected: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Nav Item ─────────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const Color _lime = Color(0xFF9EE537);
  static const Color _grey = Color(0xFF555555);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _lime.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon,
                color: selected ? _lime : _grey, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? _lime : _grey,
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tools Tab ────────────────────────────────────────────────────────────

class _ToolsTab extends StatelessWidget {
  const _ToolsTab();

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);

  @override
  Widget build(BuildContext context) {
    final tools = [
      {
        'title': 'BMI Calculator',
        'subtitle': 'Check your body mass index',
        'icon': Icons.monitor_weight_outlined,
        'color': const Color(0xFF4A90E2),
        'page': const BmiCalculatorPage(),
      },
      {
        'title': 'Calorie Calculator',
        'subtitle': 'Calculate your TDEE & macros',
        'icon': Icons.local_fire_department_outlined,
        'color': const Color(0xFFFFB347),
        'page': const CalorieCalculatorPage(),
      },
      {
        'title': 'Rest Timer',
        'subtitle': 'Time your rest between sets',
        'icon': Icons.timer_outlined,
        'color': _lime,
        'page': const RestTimerPage(),
      },
      {
        'title': 'Water Tracker',
        'subtitle': 'Track your daily hydration',
        'icon': Icons.water_drop_outlined,
        'color': const Color(0xFF4AC9E2),
        'page': const WaterTrackerPage(),
      },
      {
        'title': 'Personal Records',
        'subtitle': 'Track your best lifts & PRs',
        'icon': Icons.emoji_events_outlined,
        'color': const Color(0xFFFFD700),
        'page': const PersonalRecordsPage(),
      },
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Tools',
                style: TextStyle(
                    color: _white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Calculators & trackers',
                style: TextStyle(color: _grey, fontSize: 13.5),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: tools.length,
                  itemBuilder: (_, i) {
                    final t = tools[i];
                    final color = t['color'] as Color;
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => t['page'] as Widget),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(t['icon'] as IconData,
                                  color: color, size: 26),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t['title'] as String,
                                    style: const TextStyle(
                                        color: _white,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    t['subtitle'] as String,
                                    style: const TextStyle(
                                        color: _grey, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios,
                                color: _grey, size: 14),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Workout Tab ──────────────────────────────────────────────────────────

class _WorkoutTab extends StatefulWidget {
  const _WorkoutTab();

  @override
  State<_WorkoutTab> createState() => _WorkoutTabState();
}

class _WorkoutTabState extends State<_WorkoutTab> {
  static const Color _bg = Color(0xFF141414);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);

  final user = FirebaseAuth.instance.currentUser;
  String _searchQuery = '';
  String _filterMuscle = 'All';

  final List<String> _muscleGroups = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'Cardio'
  ];

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            isError ? const Color(0xFF3A1A1A) : const Color(0xFF1A2A10),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? _red : _lime,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: isError ? _red : _lime, fontSize: 13.5),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _deleteWorkout(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Workout',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: const Text(
          'Are you sure you want to delete this workout?',
          style: TextStyle(color: Color(0xFF888888), fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF888888))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(
                    color: Color(0xFFFF4D4D), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('workouts')
            .doc(docId)
            .delete();
        if (mounted) _showSnackBar('Workout deleted successfully.');
      } catch (_) {
        if (mounted) _showSnackBar('Failed to delete workout.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${user?.displayName?.split(' ').first ?? 'Athlete'} 👋',
                          style: const TextStyle(color: _grey, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'My Workouts',
                          style: TextStyle(
                              color: _white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddWorkoutPage()),
                    ),
                    child: Container(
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
                          const Icon(Icons.add, color: Colors.black, size: 26),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                onChanged: (v) =>
                    setState(() => _searchQuery = v.toLowerCase()),
                style: const TextStyle(color: _white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search workouts...',
                  hintStyle:
                      const TextStyle(color: Color(0xFF444444), fontSize: 14),
                  prefixIcon: const Icon(Icons.search,
                      color: Color(0xFF555555), size: 20),
                  filled: true,
                  fillColor: _card,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _lime, width: 1.5),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Muscle filter chips
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _muscleGroups.length,
                itemBuilder: (_, i) {
                  final selected = _filterMuscle == _muscleGroups[i];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _filterMuscle = _muscleGroups[i]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? _lime : _card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? _lime : _border),
                      ),
                      child: Text(
                        _muscleGroups[i],
                        style: TextStyle(
                          color: selected ? Colors.black : _grey,
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Workout list
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user?.uid)
                    .collection('workouts')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: _lime, strokeWidth: 2));
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return _buildEmptyState();
                  }

                  var docs = snapshot.data!.docs;

                  if (_searchQuery.isNotEmpty) {
                    docs = docs.where((d) {
                      final data = d.data() as Map<String, dynamic>;
                      return (data['name'] ?? '')
                              .toString()
                              .toLowerCase()
                              .contains(_searchQuery) ||
                          (data['exercise'] ?? '')
                              .toString()
                              .toLowerCase()
                              .contains(_searchQuery);
                    }).toList();
                  }

                  if (_filterMuscle != 'All') {
                    docs = docs.where((d) {
                      final data = d.data() as Map<String, dynamic>;
                      return (data['muscleGroup'] ?? '') == _filterMuscle;
                    }).toList();
                  }

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text('No workouts found.',
                          style: TextStyle(color: _grey, fontSize: 14)),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final doc = docs[i];
                      final data = doc.data() as Map<String, dynamic>;
                      return _WorkoutCard(
                        docId: doc.id,
                        data: data,
                        onDelete: () => _deleteWorkout(doc.id),
                        onEdit: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditWorkoutPage(docId: doc.id, data: data),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: _card, borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.fitness_center,
                color: Color(0xFF333333), size: 40),
          ),
          const SizedBox(height: 20),
          const Text('No workouts yet',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Tap the + button to log\nyour first workout',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFF555555), fontSize: 13.5, height: 1.6),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddWorkoutPage()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                  color: _lime, borderRadius: BorderRadius.circular(12)),
              child: const Text('Add Workout',
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Workout Card ─────────────────────────────────────────────────────────

class _WorkoutCard extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _WorkoutCard({
    required this.docId,
    required this.data,
    required this.onDelete,
    required this.onEdit,
  });

  static const Color _lime = Color(0xFF9EE537);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _grey = Color(0xFF888888);
  static const Color _white = Colors.white;

  Color _muscleColor(String muscle) {
    switch (muscle) {
      case 'Chest':
        return const Color(0xFF4A90E2);
      case 'Back':
        return const Color(0xFFE27B4A);
      case 'Legs':
        return const Color(0xFF9B4AE2);
      case 'Shoulders':
        return const Color(0xFF4AE2C4);
      case 'Arms':
        return const Color(0xFFE24A7B);
      case 'Core':
        return const Color(0xFFE2C44A);
      case 'Cardio':
        return const Color(0xFF4AE27B);
      default:
        return _lime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = data['name']?.toString() ?? 'Workout';
    final exercise = data['exercise']?.toString() ?? '';
    final sets = data['sets']?.toString() ?? '0';
    final reps = data['reps']?.toString() ?? '0';
    final weight = data['weight']?.toString() ?? '';
    final notes = data['notes']?.toString() ?? '';
    final muscle = data['muscleGroup']?.toString() ?? 'General';
    final muscleColor = _muscleColor(muscle);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: muscleColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child:
                      Icon(Icons.fitness_center, color: muscleColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: _white,
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold)),
                      Text(exercise,
                          style: const TextStyle(color: _grey, fontSize: 12.5)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: muscleColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(muscle,
                      style: TextStyle(
                          color: muscleColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),

          // Stats
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF252525),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatChip(label: 'Sets', value: sets.toString()),
                Container(width: 1, height: 30, color: const Color(0xFF333333)),
                _StatChip(label: 'Reps', value: reps.toString()),
                if (weight.isNotEmpty) ...[
                  Container(
                      width: 1, height: 30, color: const Color(0xFF333333)),
                  _StatChip(label: 'Weight', value: '${weight}kg'),
                ],
              ],
            ),
          ),

          if (notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.notes, color: _grey, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: _grey, fontSize: 12.5, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _ActionButton(
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                    color: _lime,
                    onTap: onEdit),
                const SizedBox(width: 10),
                _ActionButton(
                    icon: Icons.delete_outline,
                    label: 'Delete',
                    color: const Color(0xFFFF4D4D),
                    onTap: onDelete),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Chip ────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Color(0xFF666666), fontSize: 11)),
      ],
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 15),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
