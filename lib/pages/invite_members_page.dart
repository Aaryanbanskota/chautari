import 'package:flutter/material.dart';

class InviteMembersPage extends StatefulWidget {
  const InviteMembersPage({super.key});

  @override
  State<InviteMembersPage> createState() => _InviteMembersPageState();
}

class _InviteMembersPageState extends State<InviteMembersPage> {
  final _link = 'https://chautari.app/join/ABCD12';
  bool _approval = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invite members')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Community invite link',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Anyone with this link can request to join the community.',
                  ),
                  const SizedBox(height: 14),
                  SelectableText(
                    _link,
                    style: const TextStyle(color: Color(0xff167653)),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => _copy(context),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy link'),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Require approval'),
                  subtitle: const Text('New members need admin approval'),
                  value: _approval,
                  onChanged: (value) => setState(() => _approval = value),
                ),
                const ListTile(
                  leading: Icon(Icons.calendar_today_outlined),
                  title: Text('Set expiration'),
                  subtitle: Text('Ashad 8, 2081'),
                ),
                const ListTile(
                  leading: Icon(Icons.people_outline),
                  title: Text('Limit uses'),
                  subtitle: Text('50 members'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Recent invites',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...const [
            ('Sita Thapa', 'sita@example.com', 'Pending'),
            ('Ramesh Gurung', 'ramesh@example.com', 'Approved'),
            ('Anita Sharma', 'anita@example.com', 'Pending'),
          ].map(
            (invite) => Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(invite.$1),
                subtitle: Text(invite.$2),
                trailing: Text(invite.$3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _copy(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Invite link copied')));
  }
}
