import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../components/chautari_logo.dart';
import '../routes/app_routes.dart';
import '../styles/email_verification_page_style.dart';

class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  bool _isResending = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _restoreCooldown();
  }

  Future<void> _restoreCooldown() async {
    final preferences = await SharedPreferences.getInstance();
    final availableAt = preferences.getInt('verification_resend_available_at');
    if (availableAt == null) return;
    _startCooldown(DateTime.fromMillisecondsSinceEpoch(availableAt));
  }

  void _startCooldown(DateTime availableAt) {
    _cooldownTimer?.cancel();
    void update() {
      final seconds = availableAt.difference(DateTime.now()).inSeconds;
      if (!mounted) return;
      if (seconds <= 0) {
        _cooldownTimer?.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds = seconds);
      }
    }

    update();
    _cooldownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => update(),
    );
  }

  Future<void> _resendEmail() async {
    final email = Supabase.instance.client.auth.currentUser?.email;
    if (email == null || _isResending || _cooldownSeconds > 0) return;
    setState(() => _isResending = true);
    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      final availableAt = DateTime.now().add(const Duration(seconds: 60));
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt(
        'verification_resend_available_at',
        availableAt.millisecondsSinceEpoch,
      );
      _startCooldown(availableAt);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Confirmation email sent again.')),
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ChautariLogo(size: 104),
              const SizedBox(height: 28),
              Text(
                EmailVerificationPageStyle.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                EmailVerificationPageStyle.subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.communitySelection,
                ),
                child: const Text('I confirmed my email'),
              ),
              TextButton(
                onPressed: _isResending || _cooldownSeconds > 0
                    ? null
                    : _resendEmail,
                child: Text(
                  _isResending
                      ? 'Sending...'
                      : _cooldownSeconds > 0
                      ? 'Resend in ${_cooldownSeconds}s'
                      : 'Resend email',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
