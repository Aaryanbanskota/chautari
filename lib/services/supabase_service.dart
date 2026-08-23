import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';

import '../config/env.dart';

Future<void> initializeSupabase() async {
  await dotenv.load(fileName: '.env', isOptional: true);

  if (!AppEnv.hasSupabaseConfig) return;

  await Supabase.initialize(
    url: AppEnv.supabaseUrl,
    publishableKey: AppEnv.supabaseAnonKey,
  );
}

Future<AuthResponse> registerUser({
  required String email,
  required String password,
  required String username,
  required String displayName,
}) {
  if (!AppEnv.hasSupabaseConfig) {
    throw StateError('Supabase is not configured. Check the .env file.');
  }

  return Supabase.instance.client.auth.signUp(
    email: email,
    password: password,
    data: {'username': username, 'display_name': displayName},
  );
}

Future<AuthResponse> loginUser({
  required String email,
  required String password,
}) {
  if (!AppEnv.hasSupabaseConfig) {
    throw StateError('Supabase is not configured. Check the .env file.');
  }

  return Supabase.instance.client.auth.signInWithPassword(
    email: email,
    password: password,
  );
}

Future<void> sendPasswordResetEmail({required String email}) async {
  if (!AppEnv.hasSupabaseConfig) {
    throw StateError('Supabase is not configured. Check the .env file.');
  }

  await Supabase.instance.client.auth.resetPasswordForEmail(email);
}

Future<String> translateText({
  required String text,
  required bool nepaliToEnglish,
}) async {
  final languagePair = nepaliToEnglish ? 'ne|en' : 'en|ne';
  final response = await http.get(
    Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': languagePair,
    }),
  );

  if (response.statusCode != 200) {
    throw StateError('Translation service is unavailable right now.');
  }

  final result = jsonDecode(response.body) as Map<String, dynamic>;
  final translatedText =
      (result['responseData'] as Map<String, dynamic>?)?['translatedText'];
  if (translatedText is! String || translatedText.trim().isEmpty) {
    throw StateError('No translation was returned.');
  }
  return translatedText;
}

Future<void> updateProfile({required String displayName}) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) {
    throw StateError('Please sign in before editing your account.');
  }

  await Supabase.instance.client.auth.updateUser(
    UserAttributes(data: {'display_name': displayName}),
  );
  await Supabase.instance.client
      .from('profiles')
      .update({'display_name': displayName})
      .eq('id', user.id);
}

Future<String> uploadProfileAvatar({
  required Uint8List bytes,
  required String fileExtension,
}) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) {
    throw StateError('Please sign in before uploading a photo.');
  }

  final path = '${user.id}/avatar.$fileExtension';
  await Supabase.instance.client.storage
      .from('profile-avatars')
      .uploadBinary(path, bytes, fileOptions: const FileOptions(upsert: true));
  final avatarUrl = Supabase.instance.client.storage
      .from('profile-avatars')
      .getPublicUrl(path);
  await Supabase.instance.client
      .from('profiles')
      .update({'avatar_url': avatarUrl})
      .eq('id', user.id);
  return avatarUrl;
}
