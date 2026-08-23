import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../components/auth_field.dart';
import '../styles/create_community_page_style.dart';

class CreateCommunityPage extends StatefulWidget {
  const CreateCommunityPage({super.key});

  @override
  State<CreateCommunityPage> createState() => _CreateCommunityPageState();
}

class _CreateCommunityPageState extends State<CreateCommunityPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  String? _logoFileName;
  String? _termsFileName;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(CreateCommunityPageStyle.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            CreateCommunityPageStyle.subtitle,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          AuthField(
            controller: _nameController,
            label: 'Community name',
            icon: Icons.groups_outlined,
          ),
          const SizedBox(height: 14),
          AuthField(
            controller: _descriptionController,
            label: 'Description',
            icon: Icons.notes_outlined,
          ),
          const SizedBox(height: 14),
          AuthField(
            controller: _addressController,
            label: 'Address',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            onPressed: () async {
              final result = await FilePicker.pickFiles(type: FileType.image);
              if (result.isNotEmpty && mounted) {
                setState(() => _logoFileName = result.single.name);
              }
            },
            icon: const Icon(Icons.image_outlined),
            label: Text(_logoFileName ?? 'Add logo (optional)'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final result = await FilePicker.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['pdf', 'doc', 'docx'],
              );
              if (result.isNotEmpty && mounted) {
                setState(() => _termsFileName = result.single.name);
              }
            },
            icon: const Icon(Icons.description_outlined),
            label: Text(_termsFileName ?? 'Add terms file (optional)'),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: () {},
            child: const Text('Continue to confirmation'),
          ),
        ],
      ),
    );
  }
}
