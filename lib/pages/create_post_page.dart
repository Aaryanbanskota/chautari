import 'package:flutter/material.dart';

import '../components/community_composer.dart';
import '../config/dev_auth.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _formKey = GlobalKey<FormState>();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _bodyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          DevAuth.enabled
              ? 'Post saved to the development community.'
              : 'Post ready to publish.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CommunityComposer(
      title: 'Create post',
      subtitle: 'Sujan Karki  ·  Admin\nChautari Development Community',
      icon: Icons.edit_note,
      embedded: widget.embedded,
      fields: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ComposerTextField(
                controller: _bodyController,
                label: 'What would you like to share?',
                icon: Icons.chat_bubble_outline,
                maxLines: 6,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Write something before posting'
                    : null,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  _PostTool(icon: Icons.image_outlined, label: 'Photo'),
                  _PostTool(icon: Icons.videocam_outlined, label: 'Video'),
                  _PostTool(
                    icon: Icons.insert_drive_file_outlined,
                    label: 'File',
                  ),
                  _PostTool(
                    icon: Icons.emoji_emotions_outlined,
                    label: 'Feeling',
                  ),
                  _PostTool(icon: Icons.tag, label: 'Topic'),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: 'Public',
                decoration: const InputDecoration(
                  labelText: 'Add to',
                  prefixIcon: Icon(Icons.public),
                ),
                items: const [
                  DropdownMenuItem(value: 'Public', child: Text('Public')),
                  DropdownMenuItem(
                    value: 'Members',
                    child: Text('Members only'),
                  ),
                ],
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ],
      submitLabel: 'Publish post',
      onSubmit: _submit,
    );
  }
}

class _PostTool extends StatelessWidget {
  const _PostTool({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: IconButton(onPressed: () {}, icon: Icon(icon)),
    );
  }
}
