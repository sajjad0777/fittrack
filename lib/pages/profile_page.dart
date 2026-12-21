import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String _selectedGoal = 'Maintenance';
  bool _isEditing = false;
  bool _isLoading = false;
  bool _isSaving = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  final List<String> _goals = ['Bulking', 'Cutting', 'Maintenance'];

  static const Color _bg = Color(0xFF141414);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _fieldBg = Color(0xFF252525);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _red = Color(0xFFFF4D4D);

  final _user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    _loadProfile();
  }

  @override
  void dispose() {
    _animController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .get();
      if (doc.exists && mounted) {
        final data = doc.data()!;
        setState(() {
          _nameController.text = data['name'] ?? '';
          _ageController.text = data['age']?.toString() ?? '';
          _heightController.text = data['height']?.toString() ?? '';
          _weightController.text = data['weight']?.toString() ?? '';
          _selectedGoal = data['fitnessGoal'] ?? 'Maintenance';
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .set({
        'name': _nameController.text.trim(),
        'email': _user.email ?? '',
        'age': _ageController.text.trim(),
        'height': _heightController.text.trim(),
        'weight': _weightController.text.trim(),
        'fitnessGoal': _selectedGoal,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _user.updateDisplayName(_nameController.text.trim());
      if (mounted) {
        setState(() => _isEditing = false);
        _showSnackBar('Profile updated successfully!');
        _loadProfile();
      }
    } catch (_) {
      if (mounted) _showSnackBar('Failed to save profile.', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out',
            style: TextStyle(color: _white, fontSize: 18)),
        content: const Text('Are you sure you want to log out?',
            style: TextStyle(color: _grey, fontSize: 14, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: _grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out',
                style: TextStyle(color: _red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
        );
      }
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: _isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(color: _lime, strokeWidth: 2))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 28),
                        _buildAvatarSection(),
                        const SizedBox(height: 28),
                        _buildStatsRow(),
                        const SizedBox(height: 28),
                        _buildProfileFields(),
                        const SizedBox(height: 24),
                        _buildGoalSelector(),
                        const SizedBox(height: 32),
                        if (_isEditing) _buildSaveButton(),
                        const SizedBox(height: 16),
                        _buildLogoutButton(),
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
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Profile',
                  style: TextStyle(
                      color: _white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Manage your fitness details',
                  style: TextStyle(color: _grey, fontSize: 13.5)),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            if (_isEditing) {
              setState(() => _isEditing = false);
              _loadProfile(); // discard changes
            } else {
              setState(() => _isEditing = true);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color:
                  _isEditing ? _red.withValues(alpha: 0.12) : _lime.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: _isEditing
                      ? _red.withValues(alpha: 0.4)
                      : _lime.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isEditing ? Icons.close : Icons.edit_outlined,
                  color: _isEditing ? _red : _lime,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  _isEditing ? 'Cancel' : 'Edit',
                  style: TextStyle(
                      color: _isEditing ? _red : _lime,
                      fontSize: 13,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    final name = _nameController.text.isNotEmpty
        ? _nameController.text
        : (_user?.displayName ?? 'User');
    final email = _user?.email ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
        : 'U';

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [_lime, _lime.withValues(alpha: 0.6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: _lime.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Center(
                  child: Text(initials,
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 32,
                          fontWeight: FontWeight.bold)),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: _card,
                    shape: BoxShape.circle,
                    border: Border.all(color: _border, width: 2),
                  ),
                  child: const Icon(Icons.camera_alt, color: _grey, size: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(name,
              style: const TextStyle(
                  color: _white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(email, style: const TextStyle(color: _grey, fontSize: 13.5)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: _lime.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _lime.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flag_outlined, color: _lime, size: 13),
                const SizedBox(width: 5),
                Text(_selectedGoal,
                    style: const TextStyle(
                        color: _lime,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final height = _heightController.text;
    final weight = _weightController.text;
    final age = _ageController.text;

    double? bmi;
    if (height.isNotEmpty && weight.isNotEmpty) {
      final h = double.tryParse(height);
      final w = double.tryParse(weight);
      if (h != null && w != null && h > 0) {
        bmi = w / ((h / 100) * (h / 100));
      }
    }

    return Row(
      children: [
        _StatCard(
            label: 'Age',
            value: age.isNotEmpty ? '${age}y' : '--',
            icon: Icons.cake_outlined),
        const SizedBox(width: 10),
        _StatCard(
            label: 'Height',
            value: height.isNotEmpty ? '${height}cm' : '--',
            icon: Icons.height),
        const SizedBox(width: 10),
        _StatCard(
            label: 'Weight',
            value: weight.isNotEmpty ? '${weight}kg' : '--',
            icon: Icons.monitor_weight_outlined),
        const SizedBox(width: 10),
        _StatCard(
            label: 'BMI',
            value: bmi != null ? bmi.toStringAsFixed(1) : '--',
            icon: Icons.health_and_safety_outlined,
            highlight: bmi != null),
      ],
    );
  }

  Widget _buildProfileFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Personal Details',
            style: TextStyle(
                color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildField(
          controller: _nameController,
          label: 'Full Name',
          hint: 'Enter your full name',
          icon: Icons.person_outline,
          enabled: _isEditing,
          validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildField(
                controller: _ageController,
                label: 'Age',
                hint: '25',
                icon: Icons.cake_outlined,
                enabled: _isEditing,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildField(
                controller: _heightController,
                label: 'Height (cm)',
                hint: '175',
                icon: Icons.height,
                enabled: _isEditing,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildField(
          controller: _weightController,
          label: 'Weight (kg)',
          hint: '70',
          icon: Icons.monitor_weight_outlined,
          enabled: _isEditing,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool enabled = true,
    TextInputType keyboardType = TextInputType.text,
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
          enabled: enabled,
          keyboardType: keyboardType,
          style: const TextStyle(color: _white, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF444444), fontSize: 14),
            prefixIcon: Icon(icon,
                color: enabled ? _grey : const Color(0xFF3A3A3A), size: 18),
            filled: true,
            fillColor: enabled ? _fieldBg : const Color(0xFF1A1A1A),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1E1E1E)),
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

  Widget _buildGoalSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Fitness Goal',
            style: TextStyle(
                color: _white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(
          children: _goals.map((g) {
            final selected = _selectedGoal == g;
            final color = g == 'Bulking'
                ? const Color(0xFF4A90E2)
                : g == 'Cutting'
                    ? const Color(0xFFFF6B6B)
                    : _lime;
            return Expanded(
              child: GestureDetector(
                onTap:
                    _isEditing ? () => setState(() => _selectedGoal = g) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(right: g != _goals.last ? 10 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? color.withValues(alpha: 0.15)
                        : const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: selected ? color : const Color(0xFF2A2A2A),
                        width: selected ? 1.5 : 1),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        g == 'Bulking'
                            ? Icons.trending_up
                            : g == 'Cutting'
                                ? Icons.trending_down
                                : Icons.balance,
                        color: selected ? color : _grey,
                        size: 22,
                      ),
                      const SizedBox(height: 6),
                      Text(g,
                          style: TextStyle(
                              color: selected ? color : _grey,
                              fontSize: 12.5,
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
      ],
    );
  }

  Widget _buildSaveButton() {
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
        onPressed: _isSaving ? null : _saveProfile,
        child: _isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.black))
            : const Text('Save Changes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: _red,
          side: const BorderSide(color: Color(0xFF3A1A1A), width: 1.5),
          backgroundColor: const Color(0xFF1E1010),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _logout,
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 18),
            SizedBox(width: 8),
            Text('Log Out',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ─── Stat Card Widget ─────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  static const Color _lime = Color(0xFF9EE537);
  static const Color _card = Color(0xFF1E1E1E);
  static const Color _border = Color(0xFF2A2A2A);
  static const Color _grey = Color(0xFF888888);
  static const Color _white = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: highlight ? _lime.withValues(alpha: 0.08) : _card,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: highlight ? _lime.withValues(alpha: 0.3) : _border),
        ),
        child: Column(
          children: [
            Icon(icon, color: highlight ? _lime : _grey, size: 18),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: highlight ? _lime : _white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: _grey, fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}
