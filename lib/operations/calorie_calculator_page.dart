import 'package:flutter/material.dart';

class CalorieCalculatorPage extends StatefulWidget {
  const CalorieCalculatorPage({super.key});

  @override
  State<CalorieCalculatorPage> createState() => _CalorieCalculatorPageState();
}

class _CalorieCalculatorPageState extends State<CalorieCalculatorPage>
    with SingleTickerProviderStateMixin {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();

  String _gender = 'Male';
  String _activityLevel = 'Moderate';
  String _goal = 'Maintenance';
  bool _calculated = false;

  double? _bmr;
  double? _tdee;
  double? _targetCalories;
  double? _protein;
  double? _carbs;
  double? _fats;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _fieldBg = Color(0xFF252525);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);
  static const Color _orange = Color(0xFFFFB347);
  static const Color _blue = Color(0xFF4A90E2);

  final Map<String, double> _activityMultipliers = {
    'Sedentary': 1.2,
    'Light': 1.375,
    'Moderate': 1.55,
    'Active': 1.725,
    'Very Active': 1.9,
  };

  final Map<String, String> _activityDesc = {
    'Sedentary': 'Little or no exercise',
    'Light': '1–3 days/week',
    'Moderate': '3–5 days/week',
    'Active': '6–7 days/week',
    'Very Active': 'Physical job + gym',
  };

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _calculate() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);
    final age = double.tryParse(_ageController.text);

    if (weight == null ||
        height == null ||
        age == null ||
        weight <= 0 ||
        height <= 0 ||
        age <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: const Color(0xFF3A1A1A),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: const Row(children: [
          Icon(Icons.error_outline, color: _red, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text('Please enter valid weight, height and age.',
                style: TextStyle(color: _red, fontSize: 13.5)),
          ),
        ]),
      ));
      return;
    }

    // Mifflin-St Jeor formula
    double bmr;
    if (_gender == 'Male') {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }

    final multiplier = _activityMultipliers[_activityLevel] ?? 1.55;
    final tdee = bmr * multiplier;

    double target;
    switch (_goal) {
      case 'Bulking':
        target = tdee + 300;
        break;
      case 'Cutting':
        target = tdee - 500;
        break;
      default:
        target = tdee;
    }

    // Macros (protein 30%, carbs 45%, fat 25%)
    final protein = (target * 0.30) / 4;
    final carbs = (target * 0.45) / 4;
    final fats = (target * 0.25) / 9;

    setState(() {
      _bmr = bmr;
      _tdee = tdee;
      _targetCalories = target;
      _protein = protein;
      _carbs = carbs;
      _fats = fats;
      _calculated = true;
    });

    _animController.forward(from: 0);
  }

  void _reset() {
    setState(() {
      _calculated = false;
      _bmr = null;
      _tdee = null;
      _targetCalories = null;
      _weightController.clear();
      _heightController.clear();
      _ageController.clear();
    });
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
        title: const Text('Calorie Calculator',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoBanner(),
            const SizedBox(height: 24),
            _buildInputSection(),
            const SizedBox(height: 24),
            _buildActivitySelector(),
            const SizedBox(height: 24),
            _buildGoalSelector(),
            const SizedBox(height: 28),
            _buildCalculateButton(),
            if (_calculated) ...[
              const SizedBox(height: 28),
              SlideTransition(
                position: _slideAnim,
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    children: [
                      _buildResultCards(),
                      const SizedBox(height: 20),
                      _buildMacroBreakdown(),
                      const SizedBox(height: 20),
                      _buildMealPlan(),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.refresh, color: _grey, size: 18),
                        label: const Text('Recalculate',
                            style: TextStyle(color: _grey, fontSize: 13.5)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _orange.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _orange.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.local_fire_department,
                color: _orange, size: 22),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Uses the Mifflin-St Jeor equation to calculate your BMR and TDEE accurately.',
              style: TextStyle(
                  color: Color(0xFFBBBBBB), fontSize: 12.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputSection() {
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
          const Text('Your Details',
              style: TextStyle(
                  color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          // Gender selector
          const Text('Gender', style: TextStyle(color: _grey, fontSize: 12.5)),
          const SizedBox(height: 8),
          Row(
            children: ['Male', 'Female'].map((g) {
              final selected = _gender == g;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _gender = g),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(right: g == 'Male' ? 10 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? _lime.withValues(alpha: 0.12) : _fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selected ? _lime : _border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          g == 'Male' ? Icons.male : Icons.female,
                          color: selected ? _lime : _grey,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(g,
                            style: TextStyle(
                                color: selected ? _lime : _grey,
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal)),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildField(
                  controller: _weightController,
                  label: 'Weight',
                  hint: '70',
                  unit: 'kg',
                  icon: Icons.monitor_weight_outlined,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildField(
                  controller: _heightController,
                  label: 'Height',
                  hint: '175',
                  unit: 'cm',
                  icon: Icons.height,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _ageController,
            label: 'Age',
            hint: '25',
            unit: 'yrs',
            icon: Icons.cake_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String unit,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: _grey, fontSize: 12.5)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: _white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 14),
            prefixIcon: Icon(icon, color: _grey, size: 18),
            suffixText: unit,
            suffixStyle: const TextStyle(color: _grey, fontSize: 13),
            filled: true,
            fillColor: _fieldBg,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
              borderSide: const BorderSide(color: _lime, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Activity Level',
            style: TextStyle(
                color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Column(
            children:
                _activityMultipliers.keys.toList().asMap().entries.map((e) {
              final level = e.value;
              final selected = _activityLevel == level;
              final isLast = e.key == _activityMultipliers.length - 1;
              return GestureDetector(
                onTap: () => setState(() => _activityLevel = level),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color:
                        selected ? _lime.withValues(alpha: 0.08) : Colors.transparent,
                    borderRadius: BorderRadius.only(
                      topLeft:
                          e.key == 0 ? const Radius.circular(14) : Radius.zero,
                      topRight:
                          e.key == 0 ? const Radius.circular(14) : Radius.zero,
                      bottomLeft:
                          isLast ? const Radius.circular(14) : Radius.zero,
                      bottomRight:
                          isLast ? const Radius.circular(14) : Radius.zero,
                    ),
                    border: !isLast
                        ? const Border(
                            bottom: BorderSide(color: Color(0xFF2A2A2A)))
                        : null,
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected ? _lime : Colors.transparent,
                          border: Border.all(
                              color: selected ? _lime : _border, width: 2),
                        ),
                        child: selected
                            ? const Icon(Icons.check,
                                size: 12, color: Colors.black)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(level,
                                style: TextStyle(
                                    color: selected ? _lime : _white,
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal)),
                            Text(_activityDesc[level] ?? '',
                                style: const TextStyle(
                                    color: _grey, fontSize: 11.5)),
                          ],
                        ),
                      ),
                      Text('×${_activityMultipliers[level]}',
                          style: TextStyle(
                              color: selected ? _lime : _grey,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGoalSelector() {
    final goals = [
      {
        'label': 'Cutting',
        'icon': Icons.trending_down,
        'color': _red,
        'desc': '-500 kcal/day'
      },
      {
        'label': 'Maintenance',
        'icon': Icons.balance,
        'color': _lime,
        'desc': 'TDEE calories'
      },
      {
        'label': 'Bulking',
        'icon': Icons.trending_up,
        'color': _blue,
        'desc': '+300 kcal/day'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Goal',
            style: TextStyle(
                color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          children: goals.map((g) {
            final selected = _goal == g['label'];
            final color = g['color'] as Color;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _goal = g['label'] as String),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: g != goals.last ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? color.withValues(alpha: 0.12) : _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: selected ? color : _border,
                        width: selected ? 1.5 : 1),
                  ),
                  child: Column(
                    children: [
                      Icon(g['icon'] as IconData,
                          color: selected ? color : _grey, size: 22),
                      const SizedBox(height: 6),
                      Text(g['label'] as String,
                          style: TextStyle(
                              color: selected ? color : _white,
                              fontSize: 12.5,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                      const SizedBox(height: 2),
                      Text(g['desc'] as String,
                          style: const TextStyle(color: _grey, fontSize: 10.5)),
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

  Widget _buildCalculateButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lime,
          foregroundColor: Colors.black,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        onPressed: _calculate,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calculate_outlined, size: 20),
            SizedBox(width: 8),
            Text('Calculate Calories',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your Results',
            style: TextStyle(
                color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        // Main target calories card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_lime.withValues(alpha: 0.15), _lime.withValues(alpha: 0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _lime.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              const Text('Daily Target Calories',
                  style: TextStyle(color: _grey, fontSize: 13)),
              const SizedBox(height: 8),
              Text(
                '${_targetCalories!.toStringAsFixed(0)} kcal',
                style: const TextStyle(
                    color: _lime,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: _lime.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Goal: $_goal',
                    style: const TextStyle(
                        color: _lime,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _ResultMiniCard(
                label: 'BMR',
                value: '${_bmr!.toStringAsFixed(0)} kcal',
                subtitle: 'Base metabolic rate',
                color: _orange,
                icon: Icons.bedtime_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ResultMiniCard(
                label: 'TDEE',
                value: '${_tdee!.toStringAsFixed(0)} kcal',
                subtitle: 'With activity',
                color: _blue,
                icon: Icons.directions_run,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMacroBreakdown() {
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
          const Text('Macro Breakdown',
              style: TextStyle(
                  color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Based on 30% protein / 45% carbs / 25% fat',
              style: TextStyle(color: _grey, fontSize: 11.5)),
          const SizedBox(height: 18),
          _MacroBar(
            label: 'Protein',
            grams: _protein!,
            calories: _protein! * 4,
            color: _blue,
            percentage: 30,
          ),
          const SizedBox(height: 14),
          _MacroBar(
            label: 'Carbohydrates',
            grams: _carbs!,
            calories: _carbs! * 4,
            color: _orange,
            percentage: 45,
          ),
          const SizedBox(height: 14),
          _MacroBar(
            label: 'Fats',
            grams: _fats!,
            calories: _fats! * 9,
            color: const Color(0xFFFF6B6B),
            percentage: 25,
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlan() {
    final meals = [
      {'name': 'Breakfast', 'icon': Icons.wb_sunny_outlined, 'pct': 0.30},
      {'name': 'Lunch', 'icon': Icons.restaurant_outlined, 'pct': 0.40},
      {'name': 'Dinner', 'icon': Icons.nights_stay_outlined, 'pct': 0.30},
    ];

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
          const Text('Suggested Meal Split',
              style: TextStyle(
                  color: _white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...meals.map((m) {
            final kcal =
                (_targetCalories! * (m['pct'] as double)).toStringAsFixed(0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _lime.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(m['icon'] as IconData, color: _lime, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(m['name'] as String,
                        style: const TextStyle(color: _white, fontSize: 14)),
                  ),
                  Text('$kcal kcal',
                      style: const TextStyle(
                          color: _lime,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Result Mini Card ─────────────────────────────────────────────────────

class _ResultMiniCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _ResultMiniCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _grey = Color(0xFF888888);
  static const Color _white = Colors.white;

  @override
  Widget build(BuildContext context) {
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
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: _white, fontSize: 13, fontWeight: FontWeight.w500)),
          Text(subtitle, style: const TextStyle(color: _grey, fontSize: 11)),
        ],
      ),
    );
  }
}

// ─── Macro Bar ─────────────────────────────────────────────────────────────

class _MacroBar extends StatelessWidget {
  final String label;
  final double grams;
  final double calories;
  final Color color;
  final int percentage;

  const _MacroBar({
    required this.label,
    required this.grams,
    required this.calories,
    required this.color,
    required this.percentage,
  });

  static const Color _grey = Color(0xFF888888);
  static const Color _white = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: _white, fontSize: 13.5)),
            Text(
              '${grams.toStringAsFixed(0)}g  •  ${calories.toStringAsFixed(0)} kcal',
              style: TextStyle(
                  color: color, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 8,
            backgroundColor: const Color(0xFF2A2A2A),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: Text('$percentage% of total',
              style: const TextStyle(color: _grey, fontSize: 10.5)),
        ),
      ],
    );
  }
}
