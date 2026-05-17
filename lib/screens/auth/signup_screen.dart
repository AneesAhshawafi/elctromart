// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'auth_theme.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

/// New-user registration: Full Name, Email, Password, Confirm Password.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _nameCtrl       = TextEditingController();
  final _emailCtrl      = TextEditingController();
  final _passwordCtrl   = TextEditingController();
  final _confirmCtrl    = TextEditingController();

  bool _isLoading      = false;
  bool _obscurePass    = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ── Register ─────────────────────────────────────────────────────────────────
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final result = await context.read<AuthService>().registerWithEmailPassword(
      name:     _nameCtrl.text,
      email:    _emailCtrl.text,
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case AuthSuccess():
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const VerifyEmailScreen()),
          (_) => false,
        );
      case AuthError(:final message):
        _showSnack(message, isError: true);
    }
  }

  // ── Google Sign-Up ────────────────────────────────────────────────────────────
  Future<void> _googleSignUp() async {
    setState(() => _isLoading = true);
    final result = await context.read<AuthService>().signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);

    switch (result) {
      case AuthSuccess():
        Navigator.of(context).popUntil((r) => r.isFirst);
      case AuthError(:final message):
        _showSnack(message, isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
      ));

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAuthBg,
      body: Stack(children: [
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new,
                    color: kAuthNavy, size: 20),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(height: 32),
                Container(
                  width: 54, height: 54,
                  decoration: BoxDecoration(
                    color: kAuthOrange,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: kAuthOrange.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.bolt, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 24),
                const Text('Create account',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold,
                    color: kAuthNavy)),
                const SizedBox(height: 4),
                Text('Join ElectroMart today',
                  style: TextStyle(
                    color: kAuthNavy.withValues(alpha: 0.5), fontSize: 14)),
                const SizedBox(height: 32),

                Form(
                  key: _formKey,
                  child: Column(children: [
                    // Full Name
                    _field(
                      controller: _nameCtrl,
                      label: 'Full Name', hint: 'John Doe',
                      icon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Name is required';
                        }
                        if (v.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Email
                    _field(
                      controller: _emailCtrl,
                      label: 'Email', hint: 'you@example.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Password
                    _field(
                      controller: _passwordCtrl,
                      label: 'Password', hint: '••••••••',
                      icon: Icons.lock_outline,
                      obscure: _obscurePass,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePass
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: kAuthNavy.withValues(alpha: 0.4), size: 20),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Password is required';
                        }
                        if (v.length < 6) {
                          return 'Must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Confirm Password
                    _field(
                      controller: _confirmCtrl,
                      label: 'Confirm Password', hint: '••••••••',
                      icon: Icons.lock_outline,
                      obscure: _obscureConfirm,
                      suffix: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: kAuthNavy.withValues(alpha: 0.4), size: 20),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      validator: (v) {
                        if (v != _passwordCtrl.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ]),
                ),

                const SizedBox(height: 28),
                _primaryBtn(
                  label: 'Create Account',
                  onPressed: _isLoading ? null : _register),
                const SizedBox(height: 20),
                _divider(),
                const SizedBox(height: 20),
                _googleBtn(
                  label: 'Sign up with Google',
                  onPressed: _isLoading ? null : _googleSignUp),
                const SizedBox(height: 24),

                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: RichText(text: TextSpan(children: [
                      TextSpan(text: 'Already have an account? ',
                        style: TextStyle(
                          color: kAuthNavy.withValues(alpha: 0.5))),
                      const TextSpan(text: 'Login',
                        style: TextStyle(
                          color: kAuthOrange, fontWeight: FontWeight.bold)),
                    ])),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (_isLoading) _overlay(),
      ]),
    );
  }

  // ── Sub-widgets ───────────────────────────────────────────────────────────────


  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(color: kAuthNavy, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: kAuthOrange, size: 20),
          suffixIcon: suffix,
          labelStyle: TextStyle(color: kAuthNavy.withValues(alpha: 0.6)),
          hintStyle: TextStyle(color: kAuthNavy.withValues(alpha: 0.3)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kAuthOrange, width: 1.5)),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent)),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: Colors.redAccent, width: 1.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      );

  Widget _primaryBtn(
      {required String label, required VoidCallback? onPressed}) =>
      SizedBox(
        width: double.infinity, height: 54,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: kAuthNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
            elevation: 0,
          ),
          child: Text(label,
            style: const TextStyle(
              color: Colors.white, fontSize: 16,
              fontWeight: FontWeight.bold)),
        ),
      );

  Widget _googleBtn(
      {required String label, required VoidCallback? onPressed}) =>
      SizedBox(
        width: double.infinity, height: 54,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Center(
              child: Text('G',
                style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold,
                  color: Color(0xFF4285F4)))),
          ),
          label: Text(label,
            style: const TextStyle(
              color: kAuthNavy, fontSize: 15,
              fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: kAuthNavy.withValues(alpha: 0.2)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
            backgroundColor: Colors.white,
          ),
        ),
      );

  Widget _divider() => Row(children: [
    Expanded(child: Divider(color: kAuthNavy.withValues(alpha: 0.15))),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text('OR',
        style: TextStyle(
          color: kAuthNavy.withValues(alpha: 0.4),
          fontSize: 12, fontWeight: FontWeight.bold)),
    ),
    Expanded(child: Divider(color: kAuthNavy.withValues(alpha: 0.15))),
  ]);

  Widget _overlay() => Container(
    color: Colors.black.withValues(alpha: 0.35),
    child: const Center(
      child: CircularProgressIndicator(color: kAuthOrange)),
  );
}
