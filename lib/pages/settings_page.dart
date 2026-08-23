import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../routes/app_routes.dart';
import '../services/supabase_service.dart';
import '../styles/settings_page_style.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _displayNameController = TextEditingController();
  bool _isSaving = false;
  bool _isUploading = false;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('display_name, avatar_url')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted || profile == null) return;
      _displayNameController.text = profile['display_name'] as String? ?? '';
      setState(() => _avatarUrl = profile['avatar_url'] as String?);
    } on PostgrestException catch (error) {
      _showError(error.message);
    }
  }

  Future<void> _saveProfile() async {
    if (_displayNameController.text.trim().isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await updateProfile(displayName: _displayNameController.text.trim());
      if (mounted) _showError('Account updated.');
    } on PostgrestException catch (error) {
      _showError(error.message);
    } on AuthException catch (error) {
      _showError(error.message);
    } on StateError catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickAvatar() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result.isEmpty || result.single.path == null || !mounted) return;
    final file = File(result.single.path!);
    final extension = result.single.name.contains('.')
        ? result.single.name.split('.').last
        : 'jpg';
    setState(() => _isUploading = true);
    try {
      final url = await uploadProfileAvatar(
        bytes: await file.readAsBytes(),
        fileExtension: extension,
      );
      if (mounted) setState(() => _avatarUrl = url);
    } on PostgrestException catch (error) {
      _showError(error.message);
    } on StorageException catch (error) {
      _showError(error.message);
    } on StateError catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _isUploading = false);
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
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(SettingsPageStyle.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundImage: _avatarUrl == null
                      ? null
                      : NetworkImage(_avatarUrl!),
                  child: _avatarUrl == null
                      ? const Icon(Icons.person_outline, size: 48)
                      : null,
                ),
                IconButton.filled(
                  tooltip: 'Upload profile photo',
                  onPressed: _isUploading ? null : _pickAvatar,
                  icon: _isUploading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera_alt_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _displayNameController,
            decoration: const InputDecoration(
              labelText: 'Display name',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: Text(_isSaving ? 'Saving...' : 'Save account'),
          ),
          const Divider(height: 40),
          ListTile(
            leading: const Icon(Icons.translate),
            title: const Text('Nepali translator'),
            onTap: () => Navigator.pushNamed(context, AppRoutes.translator),
          ),
          ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text(SettingsPageStyle.communities),
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.communitySelection),
          ),
        ],
      ),
    );
  }
}
