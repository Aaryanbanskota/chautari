import 'package:flutter/material.dart';

import '../components/chautari_logo.dart';
import '../config/dev_auth.dart';
import '../routes/app_routes.dart';
import '../styles/community_selection_page_style.dart';

class CommunitySelectionPage extends StatelessWidget {
  const CommunitySelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(CommunitySelectionPageStyle.title),
        actions: [
          IconButton(
            tooltip: 'Account settings',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              CommunitySelectionPageStyle.subtitle,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 48),
            if (DevAuth.enabled) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const ChautariLogo(size: 56),
                  title: const Text(DevAuth.communityName),
                  subtitle: const Text(DevAuth.communityDescription),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.dashboard,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Development community ready for testing.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ] else ...[
              const ChautariLogo(size: 96),
              const SizedBox(height: 24),
              Text(
                CommunitySelectionPageStyle.emptyTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                CommunitySelectionPageStyle.emptySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.joinCommunity),
                icon: const Icon(Icons.group_add_outlined),
                label: const Text('Join a community'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.createCommunity),
                icon: const Icon(Icons.add_business_outlined),
                label: const Text('Create a community'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
