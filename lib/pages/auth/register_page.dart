import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../components/auth_field.dart';
import '../../components/auth_layout.dart';
import '../../config/dev_auth.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../../styles/register_page_style.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isRegistering = false;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final preferences = await SharedPreferences.getInstance();
    _usernameController.text = preferences.getString('register_username') ?? '';
    _emailController.text = preferences.getString('register_email') ?? '';
    _displayNameController.text =
        preferences.getString('register_display_name') ?? '';
  }

  Future<void> _saveDraft() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('register_username', _usernameController.text);
    await preferences.setString('register_email', _emailController.text);
    await preferences.setString(
      'register_display_name',
      _displayNameController.text,
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Future<void> register() async {
      if (!_formKey.currentState!.validate() || _isRegistering) return;

      await _saveDraft();
      setState(() => _isRegistering = true);
      try {
        if (DevAuth.enabled) {
          if (!context.mounted) return;
          Navigator.pushReplacementNamed(context, AppRoutes.communitySelection);
          return;
        }

        await registerUser(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          username: _usernameController.text.trim(),
          displayName: _displayNameController.text.trim(),
        );

        if (!context.mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.emailVerification);
      } on AuthException catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      } on StateError catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      } finally {
        if (mounted) setState(() => _isRegistering = false);
      }
    }

    return AuthLayout(
      title: RegisterPageStyle.title,
      subtitle: RegisterPageStyle.subtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthField(
              controller: _usernameController,
              label: RegisterPageStyle.usernameLabel,
              icon: Icons.person_outline,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Choose a username'
                  : null,
              onChanged: (_) => _saveDraft(),
            ),
            const SizedBox(height: 14),
            AuthField(
              controller: _displayNameController,
              label: 'Display name',
              icon: Icons.badge_outlined,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a display name'
                  : null,
              onChanged: (_) => _saveDraft(),
            ),
            const SizedBox(height: 14),
            AuthField(
              controller: _emailController,
              label: 'Email address',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => value == null || !value.contains('@')
                  ? 'Enter a valid email address'
                  : null,
              onChanged: (_) => _saveDraft(),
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
              validator: (value) => value != null && value.length >= 8
                  ? null
                  : 'Use at least 8 characters',
            ),
            const SizedBox(height: 14),
            AuthField(
              controller: _confirmPasswordController,
              label: 'Confirm password',
              icon: Icons.verified_user_outlined,
              obscureText: _obscurePassword,
              validator: (value) => value != _passwordController.text
                  ? 'Passwords do not match'
                  : null,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _isRegistering ? null : register,
              child: _isRegistering
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create account'),
            ),
          ],
        ),
      ),
    );
  }
}
