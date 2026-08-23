import 'dart:async';

import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' hide ConnectionState;

import '../config/dev_auth.dart';
import '../services/livekit_service.dart';

enum CallState {
  idle,
  joining,
  connecting,
  connected,
  reconnecting,
  disconnected,
  failed,
  leaving,
}

class CallPage extends StatefulWidget {
  const CallPage({super.key, this.communityId});
  final String? communityId;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> with WidgetsBindingObserver {
  final _service = LiveKitCallService();
  EventsListener<RoomEvent>? _listener;
  CallState _state = CallState.idle;
  String? _error;
  String _communityName = 'Community call';
  bool _speakerEnabled = false;
  DateTime? _connectedAt;
  Timer? _durationTimer;
  Duration _duration = Duration.zero;
  Set<String> _activeSpeakers = {};

  Room? get _room => _service.room;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_join());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _durationTimer?.cancel();
    unawaited(_service.leave());
    super.dispose();
  }

  Future<void> _join() async {
    if (DevAuth.enabled) {
      _fail('Calls require a connected Chautari account.');
      return;
    }
    setState(() {
      _state = CallState.joining;
      _error = null;
    });
    try {
      final context = widget.communityId == null
          ? await loadCurrentCommunityContext()
          : {'id': widget.communityId};
      final result = await _service.join(communityId: context['id']! as String);
      _communityName = result.communityName;
      _listener = result.room.createListener();
      _listener!.listen(_handleRoomEvent);
      if (!mounted) return;
      setState(() => _state = CallState.connected);
      _syncParticipants();
    } catch (error) {
      _fail(_userMessage(error));
    }
  }

  void _handleRoomEvent(RoomEvent event) {
    if (!mounted) return;
    if (event is RoomConnectedEvent) {
      _connectedAt = DateTime.now();
      _durationTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _connectedAt == null) return;
        setState(() => _duration = DateTime.now().difference(_connectedAt!));
      });
      setState(() => _state = CallState.connected);
    } else if (event is RoomReconnectingEvent) {
      setState(() => _state = CallState.reconnecting);
    } else if (event is RoomReconnectedEvent) {
      setState(() => _state = CallState.connected);
    } else if (event is RoomDisconnectedEvent) {
      setState(() => _state = CallState.disconnected);
    } else if (event is ActiveSpeakersChangedEvent) {
      setState(
        () => _activeSpeakers = event.speakers
            .map((person) => person.identity)
            .toSet(),
      );
    }
    _syncParticipants();
  }

  void _syncParticipants() {
    if (!mounted || _room == null) return;
    setState(() {});
  }

  Future<void> _toggleMicrophone() async {
    final local = _room?.localParticipant;
    if (local == null) return;
    try {
      await _service.setMicrophoneEnabled(local.isMuted);
      if (mounted) setState(() {});
    } catch (error) {
      _fail(_userMessage(error));
    }
  }

  Future<void> _toggleSpeaker() async {
    try {
      _speakerEnabled = !_speakerEnabled;
      await _service.setSpeakerEnabled(_speakerEnabled);
      if (mounted) setState(() {});
    } catch (error) {
      _fail(_userMessage(error));
    }
  }

  Future<void> _leave() async {
    setState(() => _state = CallState.leaving);
    await _service.leave();
    if (mounted) Navigator.pop(context);
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _state = CallState.failed;
      _error = message;
    });
  }

  String _userMessage(Object error) {
    final message = error.toString();
    if (message.contains('Microphone') || message.contains('permission')) {
      return 'Microphone permission is required.';
    }
    if (message.contains('403') || message.contains('approved')) {
      return 'You are not authorized to join this call.';
    }
    if (message.contains('network') || message.contains('Network')) {
      return 'Network error. Check your connection and try again.';
    }
    return 'The community call is unavailable right now.';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _room?.connectionState.name == 'disconnected' &&
        _state == CallState.connected) {
      setState(() => _state = CallState.reconnecting);
    }
  }

  @override
  Widget build(BuildContext context) {
    final local = _room?.localParticipant;
    final participants = <Participant>[
      ...?local == null ? null : [local],
      ...(_room?.remoteParticipants.values ?? const <RemoteParticipant>[]),
    ];
    return Scaffold(
      backgroundColor: const Color(0xff101211),
      appBar: AppBar(
        backgroundColor: const Color(0xff101211),
        foregroundColor: Colors.white,
        title: Text(_communityName),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              children: [
                const Text(
                  'Community audio call',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  '${participants.length} participant${participants.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _statusLabel,
                  style: const TextStyle(color: Colors.white60),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  if (_state == CallState.failed)
                    TextButton(
                      onPressed: _join,
                      child: const Text('Try again'),
                    ),
                ],
              ],
            ),
          ),
          Expanded(
            child: participants.isEmpty
                ? const Center(
                    child: Text(
                      'No one is connected yet.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(18),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: .9,
                        ),
                    itemCount: participants.length,
                    itemBuilder: (_, index) => _ParticipantTile(
                      participant: participants[index],
                      speaking: _activeSpeakers.contains(
                        participants[index].identity,
                      ),
                    ),
                  ),
          ),
          if (local != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    icon: local.isMuted
                        ? Icons.mic_off_outlined
                        : Icons.mic_none_outlined,
                    label: local.isMuted ? 'Unmute' : 'Mute',
                    onPressed: _toggleMicrophone,
                  ),
                  _CallButton(
                    icon: _speakerEnabled
                        ? Icons.volume_up
                        : Icons.hearing_outlined,
                    label: 'Speaker',
                    onPressed: _toggleSpeaker,
                  ),
                  _CallButton(
                    icon: Icons.call_end,
                    label: 'Leave',
                    background: Colors.red,
                    onPressed: _leave,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String get _statusLabel {
    if (_state == CallState.connected) return _formatDuration(_duration);
    return switch (_state) {
      CallState.joining => 'Joining call...',
      CallState.connecting => 'Connecting...',
      CallState.reconnecting => 'Reconnecting...',
      CallState.disconnected => 'Connection lost',
      CallState.failed => 'Call unavailable',
      CallState.leaving => 'Leaving call...',
      CallState.idle => 'Preparing call...',
      CallState.connected => 'Connected',
    };
  }

  String _formatDuration(Duration value) =>
      '${value.inMinutes.remainder(60).toString().padLeft(2, '0')}:${value.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.participant, required this.speaking});
  final Participant participant;
  final bool speaking;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      color: const Color(0xff242625),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: speaking ? const Color(0xff55c58a) : Colors.transparent,
        width: 2,
      ),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(radius: 34, child: Text(_initials(participant.name))),
        const SizedBox(height: 10),
        Text(
          participant.name.isEmpty ? participant.identity : participant.name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 6),
        Icon(
          participant.isMuted
              ? Icons.mic_off_outlined
              : Icons.mic_none_outlined,
          color: Colors.white70,
          size: 18,
        ),
      ],
    ),
  );

  String _initials(String name) => name.trim().isEmpty
      ? '?'
      : name
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();
}

class _CallButton extends StatelessWidget {
  const _CallButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background = const Color(0xff292b2a),
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color background;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      CircleAvatar(
        backgroundColor: background,
        radius: 28,
        child: IconButton(
          onPressed: onPressed,
          color: Colors.white,
          icon: Icon(icon),
        ),
      ),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ],
  );
}
