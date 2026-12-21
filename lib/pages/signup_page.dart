import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  static const Color _bg = Color(0xFF141414);
  static const Color _fieldBg = Color(0xFF252525);
  static const Color _lime = Color(0xFF9EE537);
  static const Color _white = Colors.white;
  static const Color _grey = Color(0xFF888888);
  static const Color _border = Color(0xFF333333);
  static const Color _red = Color(0xFFFF4D4D);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slideController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _isFilled =>
      _nameController.text.isNotEmpty &&
      _emailController.text.isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      _confirmController.text.isNotEmpty &&
      _agreeToTerms;

  bool get _passwordsMatch =>
      _confirmController.text.isEmpty ||
      _passwordController.text == _confirmController.text;

  int get _passwordStrength {
    final p = _passwordController.text;
    if (p.isEmpty) return 0;
    int score = 0;
    if (p.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[0-9]').hasMatch(p)) {
      score++;
    }
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(p)) score++;
    return score;
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Sign up failed. Please try again.';
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            isError ? const Color(0xFF3A1A1A) : const Color(0xFF1A2A10),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Row(
          children: [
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
          ],
        ),
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (!_isFilled || !_passwordsMatch) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      // 1. Create Firebase Auth user
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // 2. Update display name
      await credential.user?.updateDisplayName(_nameController.text.trim());

      // 3. Create Firestore user document with default profile.
      // The account already exists at this point, so a failure here must not
      // strand the user on the signup screen; the profile page creates the
      // document on first save if it is missing.
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(credential.user!.uid)
            .set({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'age': '',
          'height': '',
          'weight': '',
          'fitnessGoal': 'Maintenance',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        if (mounted) {
          _showSnackBar('Account created, but your profile could not be saved. '
              'You can complete it from the Profile tab.',
              isError: true);
        }
      }

      // 4. Navigate to home — no success popup
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) _showSnackBar(_friendlyError(e), isError: true);
    } catch (_) {
      if (mounted) {
        _showSnackBar('Something went wrong. Please try again.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildBackButton(),
                    const SizedBox(height: 16),
                    _buildLogo(),
                    const SizedBox(height: 28),
                    _buildTitle(),
                    const SizedBox(height: 28),
                    _buildNameField(),
                    const SizedBox(height: 16),
                    _buildEmailField(),
                    const SizedBox(height: 16),
                    _buildPasswordField(),
                    if (_passwordController.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildPasswordStrength(),
                    ],
                    const SizedBox(height: 16),
                    _buildConfirmField(),
                    const SizedBox(height: 20),
                    _buildTermsCheckbox(),
                    const SizedBox(height: 28),
                    _buildSignupButton(),
                    const SizedBox(height: 40),
                    _buildLoginLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF252525),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: const Icon(Icons.arrow_back_ios_new, color: _white, size: 16),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _lime,
            borderRadius: BorderRadius.circular(10),
          ),
          child:
              const Icon(Icons.fitness_center, color: Colors.black, size: 22),
        ),
        const SizedBox(width: 10),
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Fit',
                style: TextStyle(
                    color: _white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2),
              ),
              TextSpan(
                text: 'Track',
                style: TextStyle(
                    color: _lime,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return const Column(
      children: [
        Text('Create Account',
            style: TextStyle(
                color: _white, fontSize: 26, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),
        Text(
          'Join FitTrack and start your fitness journey\ntoday. It only takes a minute.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _grey, fontSize: 13.5, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return _inputWrapper(
      label: 'Full Name',
      child: TextFormField(
        controller: _nameController,
        onChanged: (_) => setState(() {}),
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(color: _white, fontSize: 14),
        decoration:
            _inputDecoration('Full Name', prefixIcon: Icons.person_outline),
        validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
      ),
    );
  }

  Widget _buildEmailField() {
    return _inputWrapper(
      label: 'Email Address',
      child: TextFormField(
        controller: _emailController,
        onChanged: (_) => setState(() {}),
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(color: _white, fontSize: 14),
        decoration:
            _inputDecoration('Email Address', prefixIcon: Icons.email_outlined),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Email is required';
          if (!v.contains('@')) return 'Enter a valid email';
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordField() {
    return _inputWrapper(
      label: 'Password',
      child: TextFormField(
        controller: _passwordController,
        onChanged: (_) => setState(() {}),
        obscureText: _obscurePassword,
        style: const TextStyle(color: _white, fontSize: 14),
        decoration: _inputDecoration('Password', prefixIcon: Icons.lock_outline)
            .copyWith(
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: _grey,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Password is required';
          if (v.length < 6) return 'Password must be at least 6 characters';
          return null;
        },
      ),
    );
  }

  Widget _buildPasswordStrength() {
    final strength = _passwordStrength;
    final labels = ['', 'Weak', 'Medium', 'Strong'];
    final colors = [
      Colors.transparent,
      _red,
      const Color(0xFFFFB347),
      _lime,
    ];
    return Row(
      children: [
        ...List.generate(3, (i) {
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
              decoration: BoxDecoration(
                color:
                    i < strength ? colors[strength] : const Color(0xFF333333),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
        const SizedBox(width: 10),
        Text(
          labels[strength],
          style: TextStyle(
              color: colors[strength],
              fontSize: 11.5,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildConfirmField() {
    return _inputWrapper(
      label: 'Confirm Password',
      child: TextFormField(
        controller: _confirmController,
        onChanged: (_) => setState(() {}),
        obscureText: _obscureConfirm,
        style: const TextStyle(color: _white, fontSize: 14),
        decoration:
            _inputDecoration('Confirm Password', prefixIcon: Icons.lock_outline)
                .copyWith(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: !_passwordsMatch ? _red : _border),
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirm
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: _grey,
              size: 20,
            ),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
        validator: (v) {
          if (v == null || v.isEmpty) return 'Please confirm your password';
          if (v != _passwordController.text) return 'Passwords do not match';
          return null;
        },
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: _agreeToTerms ? _lime : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                  color: _agreeToTerms ? _lime : _border, width: 1.5),
            ),
            child: _agreeToTerms
                ? const Icon(Icons.check, size: 14, color: Colors.black)
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: const TextSpan(
              style: TextStyle(color: _grey, fontSize: 13, height: 1.4),
              children: [
                TextSpan(text: 'I agree to the '),
                TextSpan(
                  text: 'Terms of Service',
                  style: TextStyle(color: _lime, fontWeight: FontWeight.w600),
                ),
                TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(color: _lime, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSignupButton() {
    final filled = _isFilled && _passwordsMatch;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: filled ? _lime : const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
        boxShadow: filled
            ? [
                BoxShadow(
                    color: _lime.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: filled && !_isLoading ? _handleSignup : null,
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.black))
                : Text('Create Account',
                    style: TextStyle(
                        color: filled ? Colors.black : _grey,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
          ),
        ),
      ),
    );
  }

  Widget _inputWrapper({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: _grey, fontSize: 12.5, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, {IconData? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 14),
      prefixIcon:
          prefixIcon != null ? Icon(prefixIcon, color: _grey, size: 20) : null,
      filled: true,
      fillColor: _fieldBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Already have an account? ',
            style: TextStyle(color: _grey, fontSize: 13.5)),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text('Log In',
              style: TextStyle(
                  color: _lime, fontSize: 13.5, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
