import 'package:flutter/material.dart';

class BmiCalculatorPage extends StatefulWidget {
  const BmiCalculatorPage({super.key});

  @override
  State<BmiCalculatorPage> createState() => _BmiCalculatorPageState();
}

class _BmiCalculatorPageState extends State<BmiCalculatorPage>
    with TickerProviderStateMixin {
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  double? _bmi;
  bool _calculated = false;

  late AnimationController _resultController;
  late Animation<double> _resultScale;
  late Animation<double> _resultFade;

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _fieldBg = Color(0xFF252525);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);

  @override
  void initState() {
    super.initState();
    _resultController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _resultScale = Tween<double>(begin: 0.7, end: 1.0).animate(
        CurvedAnimation(parent: _resultController, curve: Curves.elasticOut));
    _resultFade =
        CurvedAnimation(parent: _resultController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _resultController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _calculate() {
    final h = double.tryParse(_heightController.text);
    final w = double.tryParse(_weightController.text);

    if (h == null || w == null || h <= 0 || w <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: const Color(0xFF3A1A1A),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: const Row(children: [
          Icon(Icons.error_outline, color: _red, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text('Please enter valid height and weight.',
                style: TextStyle(color: _red, fontSize: 13.5)),
          ),
        ]),
      ));
      return;
    }

    final bmi = w / ((h / 100) * (h / 100));
    setState(() {
      _bmi = bmi;
      _calculated = true;
    });
    _resultController.forward(from: 0);
  }

  void _reset() {
    setState(() {
      _bmi = null;
      _calculated = false;
      _heightController.clear();
      _weightController.clear();
    });
  }

  String get _category {
    if (_bmi == null) return '';
    if (_bmi! < 18.5) return 'Underweight';
    if (_bmi! < 25.0) return 'Normal Weight';
    if (_bmi! < 30.0) return 'Overweight';
    return 'Obese';
  }

  Color get _categoryColor {
    if (_bmi == null) return _grey;
    if (_bmi! < 18.5) return const Color(0xFF4A90E2);
    if (_bmi! < 25.0) return _lime;
    if (_bmi! < 30.0) return const Color(0xFFFFB347);
    return _red;
  }

  String get _advice {
    if (_bmi == null) return '';
    if (_bmi! < 18.5) {
      return 'Consider increasing your caloric intake and focusing on strength training to build healthy muscle mass.';
    }
    if (_bmi! < 25.0) {
      return 'Great job! Maintain your current lifestyle with regular workouts and a balanced diet.';
    }
    if (_bmi! < 30.0) {
      return 'Consider incorporating more cardio and reducing caloric intake to reach a healthier BMI range.';
    }
    return 'It is recommended to consult a healthcare professional for a personalized fitness and nutrition plan.';
  }

  // BMI scale: 0-40+ mapped to 0-1
  double get _bmiProgress {
    if (_bmi == null) return 0;
    return (_bmi! / 40).clamp(0.0, 1.0);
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
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text('BMI Calculator',
                  style: TextStyle(
                      color: _white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Calculate your Body Mass Index',
                  style: TextStyle(color: _grey, fontSize: 13.5)),

              const SizedBox(height: 28),

              // Info banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _lime.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _lime.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _lime.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.info_outline,
                          color: _lime, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'BMI is a measure of body fat based on height and weight. It applies to adult men and women.',
                        style: TextStyle(
                            color: Color(0xFFBBBBBB),
                            fontSize: 12.5,
                            height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Input section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Enter Measurements',
                        style: TextStyle(
                            color: _white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputField(
                            controller: _heightController,
                            label: 'Height',
                            hint: '175',
                            unit: 'cm',
                            icon: Icons.height,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildInputField(
                            controller: _weightController,
                            label: 'Weight',
                            hint: '70',
                            unit: 'kg',
                            icon: Icons.monitor_weight_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _lime,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: _calculate,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calculate_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('Calculate BMI',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Result section
              if (_calculated && _bmi != null) ...[
                const SizedBox(height: 24),
                ScaleTransition(
                  scale: _resultScale,
                  child: FadeTransition(
                    opacity: _resultFade,
                    child: _buildResult(),
                  ),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _resultFade,
                  child: _buildBmiScale(),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _resultFade,
                  child: _buildAdviceCard(),
                ),
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh, color: _grey, size: 18),
                  label: const Text('Calculate Again',
                      style: TextStyle(color: _grey, fontSize: 13.5)),
                ),
              ],

              const SizedBox(height: 30),

              // BMI reference table
              _buildReferenceTable(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String unit,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: _grey, fontSize: 12.5, fontWeight: FontWeight.w500)),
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

  Widget _buildResult() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _categoryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _categoryColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          Text('Your BMI Result',
              style: TextStyle(
                  color: _categoryColor.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          Text(_bmi!.toStringAsFixed(1),
              style: TextStyle(
                  color: _categoryColor,
                  fontSize: 58,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -2)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            decoration: BoxDecoration(
              color: _categoryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(_category,
                style: TextStyle(
                    color: _categoryColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBmiScale() {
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
          const Text('BMI Scale',
              style: TextStyle(
                  color: _white, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          // Gradient scale bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Container(
              height: 12,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF4A90E2),
                    Color(0xFF9EE537),
                    Color(0xFFFFB347),
                    Color(0xFFFF4D4D),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Indicator
          LayoutBuilder(builder: (context, constraints) {
            final pos = (_bmiProgress * constraints.maxWidth)
                .clamp(6.0, constraints.maxWidth - 6);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: pos - 6,
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _white,
                          shape: BoxShape.circle,
                          border: Border.all(color: _categoryColor, width: 2.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('< 18.5',
                  style: TextStyle(color: Color(0xFF4A90E2), fontSize: 11)),
              Text('18.5–24.9', style: TextStyle(color: _lime, fontSize: 11)),
              Text('25–29.9',
                  style: TextStyle(color: Color(0xFFFFB347), fontSize: 11)),
              Text('≥ 30', style: TextStyle(color: _red, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdviceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: _categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.tips_and_updates_outlined,
                color: _categoryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recommendation',
                    style: TextStyle(
                        color: _white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(_advice,
                    style: const TextStyle(
                        color: _grey, fontSize: 13, height: 1.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferenceTable() {
    final rows = [
      ['< 18.5', 'Underweight', const Color(0xFF4A90E2)],
      ['18.5 – 24.9', 'Normal Weight', _lime],
      ['25.0 – 29.9', 'Overweight', const Color(0xFFFFB347)],
      ['≥ 30.0', 'Obese', _red],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('BMI Reference Table',
            style: TextStyle(
                color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: rows.asMap().entries.map((entry) {
              final i = entry.key;
              final r = entry.value;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  border: i < rows.length - 1
                      ? const Border(
                          bottom: BorderSide(color: Color(0xFF2A2A2A)))
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: r[2] as Color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(r[1] as String,
                          style: const TextStyle(color: _white, fontSize: 14)),
                    ),
                    Text(r[0] as String,
                        style: TextStyle(
                            color: r[2] as Color,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
