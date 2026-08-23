import 'package:flutter/material.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _selected = DateTime(2025, 5, 25);
  final _events = const {
    25: ('Blood Donation Program', 'Community Hall', '9:00 AM'),
    28: ('Skill Development Training', 'Training Room', '1:00 PM'),
    31: ('Community Meeting', 'Main Hall', '4:30 PM'),
  };

  @override
  Widget build(BuildContext context) {
    final days = List.generate(
      DateUtils.getDaysInMonth(_selected.year, _selected.month),
      (index) => DateTime(_selected.year, _selected.month, index + 1),
    );
    final leadingEmptyDays = days.first.weekday % 7;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: 'Month',
              items: const [
                DropdownMenuItem(value: 'Month', child: Text('Month')),
                DropdownMenuItem(value: 'Week', child: Text('Week')),
              ],
              onChanged: (_) {},
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => setState(
                          () => _selected = DateTime(
                            _selected.year,
                            _selected.month - 1,
                            1,
                          ),
                        ),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text(
                        '${_monthName(_selected.month)} ${_selected.year}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        onPressed: () => setState(
                          () => _selected = DateTime(
                            _selected.year,
                            _selected.month + 1,
                            1,
                          ),
                        ),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text('Sun'),
                      Text('Mon'),
                      Text('Tue'),
                      Text('Wed'),
                      Text('Thu'),
                      Text('Fri'),
                      Text('Sat'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                    itemCount: leadingEmptyDays + days.length,
                    itemBuilder: (context, index) {
                      if (index < leadingEmptyDays) {
                        return const SizedBox.shrink();
                      }
                      final day = days[index - leadingEmptyDays];
                      final hasEvent = _events.containsKey(day.day);
                      final selected = day.day == _selected.day && hasEvent;
                      return InkWell(
                        onTap: hasEvent
                            ? () => _showEvent(context, _events[day.day]!)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xff167653)
                                : hasEvent
                                ? const Color(0xffe9f6ee)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: TextStyle(
                                color: selected ? Colors.white : null,
                                fontWeight: hasEvent ? FontWeight.w700 : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "Today's events",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ..._events.values.map(
            (event) => Card(
              child: ListTile(
                leading: const Icon(
                  Icons.event_available,
                  color: Color(0xff167653),
                ),
                title: Text(event.$1),
                subtitle: Text('${event.$3}  ·  ${event.$2}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showEvent(context, event),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEvent(BuildContext context, (String, String, String) event) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        child: Material(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xffe8f5ed),
                      child: Icon(
                        Icons.event_available,
                        color: Color(0xff167653),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        event.$1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _eventDetail(Icons.schedule_outlined, event.$3),
                _eventDetail(Icons.location_on_outlined, event.$2),
                _eventDetail(
                  Icons.groups_outlined,
                  'Community Development Community',
                ),
                const SizedBox(height: 14),
                const Text(
                  'Join your community for this activity.',
                  style: TextStyle(color: Color(0xff63716c)),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Register for event'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _eventDetail(IconData icon, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xff167653)),
        const SizedBox(width: 12),
        Text(label),
      ],
    ),
  );

  String _monthName(int month) => const [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month];
}
