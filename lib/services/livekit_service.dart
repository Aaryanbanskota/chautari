import 'package:livekit_client/livekit_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveKitJoinResult {
  const LiveKitJoinResult({
    required this.room,
    required this.communityName,
    this.communityLogoUrl,
  });

  final Room room;
  final String communityName;
  final String? communityLogoUrl;
}

class LiveKitCallService {
  EventsListener<RoomEvent>? _listener;
  Room? _room;

  Room? get room => _room;

  Future<LiveKitJoinResult> join({required String communityId}) async {
    final response = await Supabase.instance.client.functions.invoke(
      'livekit-token',
      body: {'community_id': communityId},
    );
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw StateError('Call token service returned an invalid response.');
    }

    final serverUrl = data['server_url'];
    final token = data['token'];
    final communityName = data['community_name'];
    if (serverUrl is! String || token is! String || communityName is! String) {
      throw StateError('Call token service returned incomplete data.');
    }

    final room = Room();
    _room = room;
    _listener = room.createListener();
    await room.connect(serverUrl, token);
    await room.localParticipant?.setMicrophoneEnabled(true);
    return LiveKitJoinResult(
      room: room,
      communityName: communityName,
      communityLogoUrl: data['community_logo_url'] as String?,
    );
  }

  Future<void> setMicrophoneEnabled(bool enabled) async {
    final participant = _room?.localParticipant;
    if (participant == null) return;
    await participant.setMicrophoneEnabled(enabled);
  }

  Future<void> setSpeakerEnabled(bool enabled) async {
    await AudioManager.instance.setSpeakerOutputPreferred(enabled);
  }

  Future<void> leave() async {
    await _listener?.cancelAll();
    _listener = null;
    await _room?.disconnect();
    await _room?.dispose();
    _room = null;
  }
}

Future<Map<String, dynamic>> loadCurrentCommunityContext() async {
  final client = Supabase.instance.client;
  final user = client.auth.currentUser;
  if (user == null) throw StateError('Please sign in to join a call.');

  final profile = await client
      .from('profiles')
      .select('primary_community_id')
      .eq('id', user.id)
      .single();
  final communityId = profile['primary_community_id'];
  if (communityId is! String) {
    throw StateError('Choose a community before joining a call.');
  }

  final membership = await client
      .from('memberships')
      .select('status')
      .eq('user_id', user.id)
      .eq('community_id', communityId)
      .maybeSingle();
  if (membership?['status'] != 'APPROVED') {
    throw StateError('Only approved community members can join calls.');
  }
  return {'id': communityId};
}
