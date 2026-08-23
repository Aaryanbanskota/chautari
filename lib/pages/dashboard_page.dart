import 'package:flutter/material.dart';

import '../components/chautari_logo.dart';
import '../config/dev_auth.dart';
import 'create_event_page.dart';
import 'create_poll_page.dart';
import 'create_post_page.dart';
import '../routes/app_routes.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isNepali = false;

  String text(String english, String nepali) => _isNepali ? nepali : english;

  @override
  Widget build(BuildContext context) {
    final communityName = DevAuth.enabled
        ? DevAuth.communityName
        : 'Your community';
    final compact = MediaQuery.sizeOf(context).width < 820;
    return Scaffold(
      drawer: compact
          ? Drawer(child: _buildSidebar(context, communityName))
          : null,
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            const ChautariLogo(size: 36),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                communityName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _isNepali ? 'Switch to English' : 'नेपालीमा हेर्नुहोस्',
            onPressed: () => setState(() => _isNepali = !_isNepali),
            icon: const Icon(Icons.translate),
          ),
          IconButton(
            tooltip: text('Settings', 'सेटिङहरू'),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 820;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact) _buildSidebar(context, communityName),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(compact ? 16 : 22),
                  child: _buildContent(context, communityName, compact),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, String communityName) {
    final items = [
      (Icons.dashboard_outlined, text('Dashboard', 'ड्यासबोर्ड')),
      (Icons.article_outlined, text('Posts', 'पोस्टहरू')),
      (Icons.chat_bubble_outline, text('Chat', 'च्याट')),
      (Icons.event_outlined, text('Events', 'कार्यक्रमहरू')),
      (Icons.poll_outlined, text('Polls', 'मतदान')),
      (Icons.people_outline, text('Members', 'सदस्यहरू')),
      (Icons.folder_outlined, text('Files', 'फाइलहरू')),
      (Icons.campaign_outlined, text('Announcements', 'घोषणाहरू')),
    ];
    return Container(
      width: 224,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xffe3e9e5))),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 20),
        children: [
          const Center(child: ChautariLogo(size: 74)),
          const SizedBox(height: 12),
          Card(
            color: const Color(0xffeff8f2),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xffd6eee0),
                child: Icon(Icons.groups_outlined, color: Color(0xff167653)),
              ),
              title: Text(
                communityName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(text('Primary community', 'मुख्य समुदाय')),
            ),
          ),
          const SizedBox(height: 14),
          ...items.map(
            (item) => ListTile(
              dense: true,
              selected: item.$2 == text('Dashboard', 'ड्यासबोर्ड'),
              selectedTileColor: const Color(0xffe9f6ee),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              leading: Icon(item.$1, size: 19),
              title: Text(item.$2),
              onTap: () {
                if (item.$2 == text('Chat', 'च्याट')) {
                  Navigator.pushNamed(context, AppRoutes.chat);
                } else if (item.$2 == text('Events', 'कार्यक्रमहरू')) {
                  Navigator.pushNamed(context, AppRoutes.calendar);
                }
              },
            ),
          ),
          const Divider(height: 28),
          ListTile(
            dense: true,
            leading: const Icon(Icons.settings_outlined, size: 19),
            title: Text(text('Community settings', 'समुदाय सेटिङहरू')),
            onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    String communityName,
    bool compact,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(compact ? 18 : 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xff185b58), Color(0xff2e8c71)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white,
                          child: ChautariLogo(size: 50),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            communityName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      text(
                        'Together we grow, together we create.',
                        'सँगै बढौं, सँगै सिर्जना गरौं।',
                      ),
                      style: const TextStyle(color: Color(0xffd8f1e4)),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _headerTag(
                          Icons.public,
                          text('Public community', 'सार्वजनिक समुदाय'),
                        ),
                        _headerTag(
                          Icons.people_alt_outlined,
                          text('128 members', '१२८ सदस्य'),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      child: ChautariLogo(size: 62),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            communityName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            text(
                              'Together we grow, together we create.',
                              'सँगै बढौं, सँगै सिर्जना गरौं।',
                            ),
                            style: const TextStyle(color: Color(0xffd8f1e4)),
                          ),
                          const SizedBox(height: 13),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _headerTag(
                                Icons.public,
                                text('Public community', 'सार्वजनिक समुदाय'),
                              ),
                              _headerTag(
                                Icons.people_alt_outlined,
                                text('128 members', '१२८ सदस्य'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!compact)
                      FilledButton.icon(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.inviteMembers,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xff185b58),
                        ),
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        label: Text(
                          text('Invite members', 'सदस्य निम्त्याउनुहोस्'),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _actionCard(
              Icons.edit_note,
              text('Create post', 'पोस्ट बनाउनुहोस्'),
              text('Share with the community', 'समुदायसँग साझा गर्नुहोस्'),
              onTap: () => _showComposerDialog(
                context,
                const CreatePostPage(embedded: true),
              ),
              const Color(0xffdff4e7),
              compact: compact,
            ),
            _actionCard(
              Icons.event_available,
              text('Create event', 'कार्यक्रम बनाउनुहोस्'),
              text('Organize an activity', 'गतिविधि आयोजना गर्नुहोस्'),
              const Color(0xffeee5ff),
              onTap: () => _showComposerDialog(
                context,
                const CreateEventPage(embedded: true),
              ),
              compact: compact,
            ),
            _actionCard(
              Icons.poll_outlined,
              text('Create poll', 'मतदान बनाउनुहोस्'),
              text('Ask the community', 'समुदायलाई सोध्नुहोस्'),
              const Color(0xfffff0d4),
              onTap: () => _showComposerDialog(
                context,
                const CreatePollPage(embedded: true),
              ),
              compact: compact,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (compact)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAnnouncements(context),
              const SizedBox(height: 18),
              _buildRightRail(context),
            ],
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildAnnouncements(context)),
              const SizedBox(width: 18),
              Expanded(child: _buildRightRail(context)),
            ],
          ),
      ],
    );
  }

  Widget _buildAnnouncements(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(text('Announcements', 'घोषणाहरू')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xffdff4e7),
                      child: Icon(
                        Icons.campaign_outlined,
                        color: Color(0xff167653),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        text(
                          'Community clean-up drive this Saturday!',
                          'यस शनिबार समुदाय सफाइ अभियान!',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.push_pin_outlined, size: 18),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  text(
                    'Join us this Saturday at 7 AM for a community clean-up drive.',
                    'शनिबार बिहान ७ बजे समुदाय सफाइ अभियानमा सहभागी हुनुहोस्।',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  text('Admin · 2 hours ago', 'व्यवस्थापक · २ घण्टा अघि'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _sectionTitle(text('Recent posts', 'हालैका पोस्टहरू')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(child: Icon(Icons.person_outline)),
                    const SizedBox(width: 10),
                    const Text(
                      'Sujan Karki',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  text(
                    'Had an amazing time in today’s football match! Great teamwork everyone.',
                    'आजको फुटबल खेलमा धेरै रमाइलो भयो! सबैको उत्कृष्ट टिमवर्क।',
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 128,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xffcce4d7),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.photo_library_outlined,
                      size: 42,
                      color: Color(0xff40866b),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  text('24 likes   ·   5 comments', '२४ लाइक   ·   ५ टिप्पणी'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightRail(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle(text('Upcoming events', 'आगामी कार्यक्रमहरू')),
        Card(
          child: Column(
            children: [
              _eventTile(
                '25',
                'MAY',
                text('Blood donation program', 'रक्तदान कार्यक्रम'),
                () => Navigator.pushNamed(context, AppRoutes.calendar),
              ),
              _eventTile(
                '28',
                'MAY',
                text('Youth leadership workshop', 'युवा नेतृत्व कार्यशाला'),
                () => Navigator.pushNamed(context, AppRoutes.calendar),
              ),
              _eventTile(
                '02',
                'JUN',
                text('Tree plantation drive', 'वृक्षारोपण अभियान'),
                () => Navigator.pushNamed(context, AppRoutes.calendar),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _sectionTitle(text('Community stats', 'समुदाय तथ्याङ्क')),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat('128', text('Members', 'सदस्य')),
                _stat('42', text('Posts', 'पोस्ट')),
                _stat('7', text('Events', 'कार्यक्रम')),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      title,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    ),
  );

  Widget _headerTag(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );

  Widget _actionCard(
    IconData icon,
    String title,
    String subtitle,
    Color color, {
    bool compact = false,
    required VoidCallback onTap,
  }) => SizedBox(
    width: compact ? double.infinity : 210,
    child: Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: const Color(0xff167653)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xff6a7772),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _eventTile(
    String day,
    String month,
    String title,
    VoidCallback onTap,
  ) => ListTile(
    leading: Container(
      width: 42,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xffffe7e1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            month,
            style: const TextStyle(fontSize: 10, color: Color(0xffb84b3a)),
          ),
          Text(day, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
    title: Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    ),
    subtitle: Text(
      text('Community activity', 'समुदाय गतिविधि'),
      style: const TextStyle(fontSize: 11),
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );

  void _showComposerDialog(BuildContext context, Widget child) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .32),
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }

  Widget _stat(String value, String label) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xff185b58),
        ),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(fontSize: 11)),
    ],
  );
}
