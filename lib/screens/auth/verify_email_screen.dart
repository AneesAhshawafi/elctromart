// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'auth_theme.dart';

/// ── Verify Email Screen ────────────────────────────────────────────────────────
///
/// Shown immediately after Email/Password registration AND when a signed-in
/// user's email is not yet verified. Blocks access to [MainScreen].
///
/// Exposes exactly 3 required buttons:
///   1. "I have verified / Check Status"
///   2. "Resend Link"
///   3. "Back to Login"
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isCheckingStatus = false;
  bool _isResending      = false;

  // ── Button 1: Check Status ─────────────────────────────────────────────────

  Future<void> _checkStatus() async {
    setState(() => _isCheckingStatus = true);

    final auth     = context.read<AuthService>();
    final verified = await auth.checkEmailVerified();

    if (!mounted) return;
    setState(() => _isCheckingStatus = false);

    if (verified) {
      // ✅ Verified — return to _AuthGate; StreamBuilder sees verified user → MainScreen.
      Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
    } else {
      // ❌ Still not verified — warn the user.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '⚠️ Please check your inbox and click the link first.'),
          backgroundColor: Colors.orangeAccent,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 4),
        ),
      );
    }
  }

  // ── Button 2: Resend Link ──────────────────────────────────────────────────

  Future<void> _resendLink() async {
    setState(() => _isResending = true);

    final auth   = context.read<AuthService>();
    final result = await auth.sendEmailVerificationLink();

    if (!mounted) return;
    setState(() => _isResending = false);

    switch (result) {
      case AuthSuccess():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '📧 Link resent to ${auth.currentUser?.email ?? "your email"}.'),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      case AuthError(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  // ── Button 3: Back to Login ────────────────────────────────────────────────

  Future<void> _backToLogin() async {
    await context.read<AuthService>().signOut();
    if (!mounted) return;
    // Named route '/' in main.dart returns to _AuthGate → WelcomeScreen.
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final userEmail =
        context.read<AuthService>().currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: kAuthBg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kAuthNavy, kAuthNavyL, Color(0xFFF4F5F7)],
            stops: [0.0, 0.3, 0.55],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            const SizedBox(height: 48),

            // ── Email icon ──────────────────────────────────────────────
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                color: kAuthOrange.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: kAuthOrange.withValues(alpha: 0.5), width: 2),
              ),
              child: const Icon(
                Icons.mark_email_unread_outlined,
                color: kAuthOrange, size: 48,
              ),
            ),

            const SizedBox(height: 28),

            // ── Title ───────────────────────────────────────────────────
            const Text('Verify your email',
              style: TextStyle(
                color: Colors.white, fontSize: 26,
                fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // ── Subtitle ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'We sent a verification link to\n$userEmail',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14, height: 1.6),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Click the link in that email, then return here to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
              ),
            ),

            const SizedBox(height: 48),

            // ── Action card ─────────────────────────────────────────────
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F5F7),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(32)),
                ),
                padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // ── Button 1: Check Status ──────────────────────────
                    SizedBox(
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed:
                            _isCheckingStatus ? null : _checkStatus,
                        icon: _isCheckingStatus
                            ? const SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                            : const Icon(
                                Icons.verified_outlined,
                                color: Colors.white, size: 20),
                        label: Text(
                          _isCheckingStatus
                              ? 'Checking...'
                              : 'I have verified / Check Status',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAuthNavy,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── Button 2: Resend Link ───────────────────────────
                    SizedBox(
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: _isResending ? null : _resendLink,
                        icon: _isResending
                            ? SizedBox(
                                width: 18, height: 18,
                                child: CircularProgressIndicator(
                                  color: kAuthOrange, strokeWidth: 2))
                            : const Icon(
                                Icons.send_outlined,
                                color: kAuthOrange, size: 20),
                        label: Text(
                          _isResending ? 'Sending...' : 'Resend Link',
                          style: const TextStyle(
                            color: kAuthOrange,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: kAuthOrange, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),

                    const Spacer(),
                    Divider(color: kAuthNavy.withValues(alpha: 0.1)),
                    const SizedBox(height: 12),

                    // ── Button 3: Back to Login ─────────────────────────
                    TextButton.icon(
                      onPressed: _backToLogin,
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: kAuthNavy.withValues(alpha: 0.5), size: 16),
                      label: Text('Back to Login',
                        style: TextStyle(
                          color: kAuthNavy.withValues(alpha: 0.6),
                          fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
