import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../components/auth_field.dart';
import '../../components/auth_layout.dart';
import '../../config/dev_auth.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../../styles/login_page_style.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoggingIn = false;
  bool _isSendingReset = false;
  int _resetCooldownSeconds = 0;
  Timer? _resetCooldownTimer;

  @override
  void initState() {
    super.initState();
    _restoreLoginIdentifier();
    _restoreResetCooldown();
  }

  @override
  void dispose() {
    _resetCooldownTimer?.cancel();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _restoreResetCooldown() async {
    final preferences = await SharedPreferences.getInstance();
    final availableAt = preferences.getInt('password_reset_available_at');
    if (availableAt == null) return;
    _startResetCooldown(DateTime.fromMillisecondsSinceEpoch(availableAt));
  }

  Future<void> _restoreLoginIdentifier() async {
    final preferences = await SharedPreferences.getInstance();
    final lastIdentifier = preferences.getString('last_login_identifier');
    if (!mounted ||
        lastIdentifier == null ||
        _usernameController.text.isNotEmpty) {
      return;
    }
    _usernameController.text = lastIdentifier;
  }

  Future<void> _rememberLoginIdentifier(String value) async {
    final identifier = value.trim();
    final preferences = await SharedPreferences.getInstance();
    if (identifier.isEmpty) {
      await preferences.remove('last_login_identifier');
    } else {
      await preferences.setString('last_login_identifier', identifier);
    }
  }

  void _startResetCooldown(DateTime availableAt) {
    _resetCooldownTimer?.cancel();
    void update() {
      final seconds = availableAt.difference(DateTime.now()).inSeconds;
      if (!mounted) return;
      if (seconds <= 0) {
        _resetCooldownTimer?.cancel();
        setState(() => _resetCooldownSeconds = 0);
      } else {
        setState(() => _resetCooldownSeconds = seconds);
      }
    }

    update();
    _resetCooldownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => update(),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate() || _isLoggingIn) return;
    setState(() => _isLoggingIn = true);
    try {
      if (DevAuth.enabled) {
        if (!DevAuth.matches(
          email: _usernameController.text,
          password: _passwordController.text,
        )) {
          _showError('Use the development credentials shown below.');
          return;
        }
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.communitySelection);
        }
        return;
      }

      final response = await loginUser(
        email: _usernameController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      final isVerified = response.user?.emailConfirmedAt != null;
      Navigator.pushReplacementNamed(
        context,
        isVerified ? AppRoutes.communitySelection : AppRoutes.emailVerification,
      );
    } on AuthException catch (error) {
      _showError(error.message);
    } on StateError catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _usernameController.text.trim();
    if (!email.contains('@') || _isSendingReset) {
      _showError('Enter your email address first.');
      return;
    }
    if (_resetCooldownSeconds > 0) return;
    setState(() => _isSendingReset = true);
    try {
      await sendPasswordResetEmail(email: email);
      final availableAt = DateTime.now().add(const Duration(seconds: 60));
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt(
        'password_reset_available_at',
        availableAt.millisecondsSinceEpoch,
      );
      _startResetCooldown(availableAt);
      _showError('Password reset email sent.');
    } on AuthException catch (error) {
      _showError(error.message);
    } on StateError catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _isSendingReset = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: LoginPageStyle.title,
      subtitle: LoginPageStyle.subtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (DevAuth.enabled) ...[
              Text(
                'Development account: ${DevAuth.email} / ${DevAuth.password}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
            ],
            AuthField(
              controller: _usernameController,
              label: LoginPageStyle.usernameLabel,
              icon: Icons.person_outline,
              onChanged: _rememberLoginIdentifier,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your username or email'
                  : null,
            ),
            const SizedBox(height: 14),
            AuthField(
              controller: _passwordController,
              label: 'Password',
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Enter your password' : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isSendingReset ? null : _forgotPassword,
                child: Text(
                  _isSendingReset
                      ? 'Sending reset email...'
                      : _resetCooldownSeconds > 0
                      ? 'Try again in ${_resetCooldownSeconds}s'
                      : 'Forgot password?',
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _isLoggingIn ? null : _login,
              child: _isLoggingIn
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
