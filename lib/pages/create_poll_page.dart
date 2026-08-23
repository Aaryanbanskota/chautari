import 'package:flutter/material.dart';

import '../components/community_composer.dart';
import '../config/dev_auth.dart';

class CreatePollPage extends StatefulWidget {
  const CreatePollPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CreatePollPage> createState() => _CreatePollPageState();
}

class _CreatePollPageState extends State<CreatePollPage> {
  final _formKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final _options = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    _questionController.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          DevAuth.enabled
              ? 'Poll saved for the development community.'
              : 'Poll ready to publish.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CommunityComposer(
      title: 'Create poll',
      subtitle: 'Ask your community and collect a clear answer',
      icon: Icons.poll_outlined,
      embedded: widget.embedded,
      fields: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ComposerTextField(
                controller: _questionController,
                label: 'Question',
                icon: Icons.help_outline,
                maxLines: 1,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a question'
                    : null,
              ),
              const SizedBox(height: 14),
              ..._options.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: ComposerTextField(
                    controller: entry.value,
                    label: 'Option ${entry.key + 1}',
                    icon: Icons.radio_button_checked,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter an option'
                        : null,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _options.add(TextEditingController())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add option'),
                ),
              ),
            ],
          ),
        ),
      ],
      submitLabel: 'Publish poll',
      onSubmit: _submit,
    );
  }
}
