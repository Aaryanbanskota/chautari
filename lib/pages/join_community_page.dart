import 'package:flutter/material.dart';

import '../components/auth_field.dart';
import '../routes/app_routes.dart';
import '../styles/join_community_page_style.dart';

class JoinCommunityPage extends StatefulWidget {
  const JoinCommunityPage({super.key});

  @override
  State<JoinCommunityPage> createState() => _JoinCommunityPageState();
}

class _JoinCommunityPageState extends State<JoinCommunityPage> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(JoinCommunityPageStyle.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            JoinCommunityPageStyle.subtitle,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          AuthField(
            controller: _codeController,
            label: 'Community join code',
            icon: Icons.key_outlined,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: () {}, child: const Text('Request to join')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.link),
            label: const Text('Use invitation link'),
          ),
          const SizedBox(height: 28),
          TextButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.createCommunity),
            child: const Text('Create a community instead'),
          ),
        ],
      ),
    );
  }
}
