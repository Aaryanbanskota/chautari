import 'package:flutter/material.dart';

import '../components/community_composer.dart';
import '../config/dev_auth.dart';

class CreateEventPage extends StatefulWidget {
  const CreateEventPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<CreateEventPage> createState() => _CreateEventPageState();
}

class _CreateEventPageState extends State<CreateEventPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      initialDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date != null) setState(() => _date = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
    );
    if (time != null) setState(() => _time = time);
  }

  void _submit() {
    if (!_formKey.currentState!.validate() || _date == null) {
      if (_date == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Choose an event date')));
      }
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          DevAuth.enabled
              ? 'Event saved for the development community.'
              : 'Event ready to publish.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CommunityComposer(
      title: 'Create event',
      subtitle: 'Plan a community activity',
      icon: Icons.event_available,
      embedded: widget.embedded,
      fields: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              ComposerTextField(
                controller: _titleController,
                label: 'Event name',
                icon: Icons.title,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter an event name'
                    : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _date == null
                            ? 'Date *'
                            : '${_date!.day}/${_date!.month}/${_date!.year}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(_time?.format(context) ?? 'Time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ComposerTextField(
                controller: _locationController,
                label: 'Location',
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 14),
              ComposerTextField(
                controller: _detailsController,
                label: 'Details',
                icon: Icons.notes_outlined,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ],
      submitLabel: 'Publish event',
      onSubmit: _submit,
    );
  }
}
