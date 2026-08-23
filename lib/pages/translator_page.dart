import 'package:flutter/material.dart';

import '../components/auth_field.dart';
import '../services/supabase_service.dart';

class TranslatorPage extends StatefulWidget {
  const TranslatorPage({super.key});

  @override
  State<TranslatorPage> createState() => _TranslatorPageState();
}

class _TranslatorPageState extends State<TranslatorPage> {
  final _inputController = TextEditingController();
  String _translation = '';
  bool _nepaliToEnglish = false;
  bool _isTranslating = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isTranslating) return;
    setState(() => _isTranslating = true);
    try {
      final translation = await translateText(
        text: text,
        nepaliToEnglish: _nepaliToEnglish,
      );
      if (mounted) setState(() => _translation = translation);
    } on StateError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isTranslating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sourceLabel = _nepaliToEnglish ? 'Nepali' : 'English';
    final targetLabel = _nepaliToEnglish ? 'English' : 'Nepali';
    return Scaffold(
      appBar: AppBar(title: const Text('Nepali translator')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('English to Nepali')),
              ButtonSegment(value: true, label: Text('Nepali to English')),
            ],
            selected: {_nepaliToEnglish},
            onSelectionChanged: (selection) =>
                setState(() => _nepaliToEnglish = selection.first),
          ),
          const SizedBox(height: 24),
          AuthField(
            controller: _inputController,
            label: '$sourceLabel text',
            icon: Icons.translate,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isTranslating ? null : _translate,
            icon: const Icon(Icons.translate),
            label: Text(_isTranslating ? 'Translating...' : 'Translate'),
          ),
          const SizedBox(height: 28),
          Text(targetLabel, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          SelectableText(
            _translation.isEmpty
                ? 'Your translation will appear here.'
                : _translation,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ],
      ),
    );
  }
}
