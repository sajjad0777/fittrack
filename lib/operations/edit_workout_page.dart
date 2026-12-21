import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditWorkoutPage extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;

  const EditWorkoutPage({super.key, required this.docId, required this.data});

  @override
  State<EditWorkoutPage> createState() => _EditWorkoutPageState();
}

class _EditWorkoutPageState extends State<EditWorkoutPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _exerciseController;
  late TextEditingController _setsController;
  late TextEditingController _repsController;
  late TextEditingController _weightController;
  late TextEditingController _notesController;
  late String _selectedMuscle;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;

  static const Color _bg = Color(0xFF141414);
  static const Color _fieldBg = Color(0xFF1E1E1E);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);

  final List<String> _muscleGroups = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
    'Cardio'
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing data
    _nameController = TextEditingController(text: widget.data['name'] ?? '');
    _exerciseController =
        TextEditingController(text: widget.data['exercise'] ?? '');
    _setsController =
        TextEditingController(text: widget.data['sets']?.toString() ?? '');
    _repsController =
        TextEditingController(text: widget.data['reps']?.toString() ?? '');
    _weightController =
        TextEditingController(text: widget.data['weight']?.toString() ?? '');
    _notesController = TextEditingController(text: widget.data['notes'] ?? '');
    _selectedMuscle = widget.data['muscleGroup'] ?? 'Chest';

    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _exerciseController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor:
          isError ? const Color(0xFF3A1A1A) : const Color(0xFF1A2A10),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      content: Row(children: [
        Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? _red : _lime, size: 18),
        const SizedBox(width: 10),
        Expanded(
            child: Text(msg,
                style:
                    TextStyle(color: isError ? _red : _lime, fontSize: 13.5))),
      ]),
    ));
  }

  Future<void> _updateWorkout() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('workouts')
          .doc(widget.docId)
          .update({
        'name': _nameController.text.trim(),
        'exercise': _exerciseController.text.trim(),
        'sets': _setsController.text.trim(),
        'reps': _repsController.text.trim(),
        'weight': _weightController.text.trim(),
        'notes': _notesController.text.trim(),
        'muscleGroup': _selectedMuscle,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSnackBar('Workout updated successfully!');
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar('Failed to update workout.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child:
                const Icon(Icons.arrow_back_ios_new, color: _white, size: 16),
          ),
        ),
        title: const Text('Edit Workout',
            style: TextStyle(
                color: _white, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // Subtle "unsaved changes" indicator
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _lime.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text('Editing',
                style: TextStyle(
                    color: _lime, fontSize: 11.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SlideTransition(
        position: _slideAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Workout Info'),
                const SizedBox(height: 14),
                _buildField(
                  controller: _nameController,
                  label: 'Workout Name',
                  hint: 'e.g. Chest Day, Push Day',
                  icon: Icons.label_outline,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _exerciseController,
                  label: 'Exercise',
                  hint: 'e.g. Bench Press, Squat',
                  icon: Icons.sports_gymnastics,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Exercise is required' : null,
                ),
                const SizedBox(height: 24),
                _sectionTitle('Muscle Group'),
                const SizedBox(height: 14),
                _buildMuscleSelector(),
                const SizedBox(height: 24),
                _sectionTitle('Sets & Reps'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _setsController,
                        label: 'Sets',
                        hint: '4',
                        icon: Icons.repeat,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildField(
                        controller: _repsController,
                        label: 'Reps',
                        hint: '12',
                        icon: Icons.loop,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: _weightController,
                  label: 'Weight (kg) — optional',
                  hint: 'e.g. 80',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                _sectionTitle('Notes'),
                const SizedBox(height: 14),
                _buildField(
                  controller: _notesController,
                  label: 'Notes (optional)',
                  hint: 'e.g. Increase weight next session',
                  icon: Icons.notes,
                  maxLines: 3,
                ),
                const SizedBox(height: 32),
                _buildUpdateButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(
          color: _white, fontSize: 16, fontWeight: FontWeight.bold));

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: _grey, fontSize: 12.5, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: _white, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 14),
            prefixIcon:
                maxLines == 1 ? Icon(icon, color: _grey, size: 18) : null,
            filled: true,
            fillColor: _fieldBg,
            contentPadding: EdgeInsets.symmetric(
                horizontal: 16, vertical: maxLines > 1 ? 14 : 0),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _red, width: 1.5),
            ),
            errorStyle: const TextStyle(color: _red, fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _muscleGroups.map((m) {
        final selected = _selectedMuscle == m;
        return GestureDetector(
          onTap: () => setState(() => _selectedMuscle = m),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? _lime : _fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: selected ? _lime : _border),
            ),
            child: Text(m,
                style: TextStyle(
                    color: selected ? Colors.black : _grey,
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUpdateButton() {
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
        onPressed: _isLoading ? null : _updateWorkout,
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.black))
            : const Text('Update Workout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
