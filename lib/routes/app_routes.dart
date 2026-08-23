import 'package:flutter/material.dart';

import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/community_selection_page.dart';
import '../pages/create_community_page.dart';
import '../pages/create_event_page.dart';
import '../pages/create_poll_page.dart';
import '../pages/create_post_page.dart';
import '../pages/calendar_page.dart';
import '../pages/chat_page.dart';
import '../pages/call_page.dart';
import '../pages/invite_members_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/email_verification_page.dart';
import '../pages/join_community_page.dart';
import '../pages/loading_page.dart';
import '../pages/settings_page.dart';
import '../pages/translator_page.dart';

abstract final class AppRoutes {
  static const loading = '/';
  static const login = '/login';
  static const register = '/register';
  static const emailVerification = '/verify-email';
  static const communitySelection = '/communities';
  static const joinCommunity = '/communities/join';
  static const createCommunity = '/communities/create';
  static const createPost = '/communities/posts/create';
  static const createEvent = '/communities/events/create';
  static const createPoll = '/communities/polls/create';
  static const calendar = '/calendar';
  static const chat = '/chat';
  static const call = '/chat/call';
  static const inviteMembers = '/communities/invite';
  static const dashboard = '/dashboard';
  static const settings = '/settings';
  static const translator = '/translator';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    return PageRouteBuilder<void>(
      settings: routeSettings,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => switch (routeSettings.name) {
        login => const LoginPage(),
        register => const RegisterPage(),
        emailVerification => const EmailVerificationPage(),
        communitySelection => const CommunitySelectionPage(),
        joinCommunity => const JoinCommunityPage(),
        createCommunity => const CreateCommunityPage(),
        createPost => const CreatePostPage(),
        createEvent => const CreateEventPage(),
        createPoll => const CreatePollPage(),
        calendar => const CalendarPage(),
        chat => const ChatPage(),
        call => const CallPage(),
        inviteMembers => const InviteMembersPage(),
        dashboard => const DashboardPage(),
        settings => const SettingsPage(),
        translator => const TranslatorPage(),
        _ => const LoadingPage(),
      },
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: SlideTransition(
          position:
              Tween<Offset>(
                begin: const Offset(0.015, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
          child: child,
        ),
      ),
    );
  }
}
