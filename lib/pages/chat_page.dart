import 'package:flutter/material.dart';

import '../config/dev_auth.dart';
import '../services/livekit_service.dart';
import 'call_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  String? _communityId;
  String? _callError;

  @override
  void initState() {
    super.initState();
    _loadCommunity();
  }

  Future<void> _loadCommunity() async {
    if (DevAuth.enabled) {
      setState(
        () => _callError = 'Calls require a connected Chautari account.',
      );
      return;
    }
    try {
      final context = await loadCurrentCommunityContext();
      if (mounted) setState(() => _communityId = context['id'] as String);
    } catch (error) {
      if (mounted) setState(() => _callError = error.toString());
    }
  }

  void _openCall() {
    if (_communityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_callError ?? 'Call is unavailable right now.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CallPage(communityId: _communityId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Row(
        children: [
          SizedBox(
            width: 190,
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: const [
                Text(
                  'Conversations',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 14),
                ListTile(
                  selected: true,
                  leading: Icon(Icons.groups),
                  title: Text('General Chat'),
                  subtitle: Text('128 members'),
                ),
                ListTile(
                  leading: Icon(Icons.event),
                  title: Text('Event Organizers'),
                ),
                ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text('Youth Group'),
                ),
                ListTile(
                  leading: Icon(Icons.campaign_outlined),
                  title: Text('Announcements'),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'General Chat',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    _communityId == null
                        ? 'Community conversation'
                        : 'Ready for an audio call',
                  ),
                  trailing: IconButton(
                    tooltip: 'Start audio call',
                    onPressed: _openCall,
                    icon: const Icon(
                      Icons.call_outlined,
                      color: Color(0xff167653),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
                      _Message(
                        name: 'Sujan Karki',
                        text:
                            'Hey everyone! Do not forget about the community clean-up drive this Saturday at 7 AM.',
                        mine: false,
                      ),
                      _Message(
                        name: 'Anita Gurung',
                        text: "I'll bring the trash bags and gloves.",
                        mine: true,
                      ),
                      _Message(
                        name: 'Ramesh Magar',
                        text:
                            "See you all there! Let's make our community cleaner and better!",
                        mine: false,
                      ),
                      _Message(
                        name: 'Prakash Rai',
                        text:
                            'Great initiative! I will also bring some refreshments for everyone.',
                        mine: false,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      suffixIcon: IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.send),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.name, required this.text, required this.mine});
  final String name;
  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 360),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mine ? const Color(0xffe7f5ed) : const Color(0xfff1f2f1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(text),
        ],
      ),
    ),
  );
}
