<div align="center">
	<img src="lib/logo.png" alt="Chautari logo" width="128" />
	<h1>Chautari</h1>
	<p><strong>Every community deserves a digital home.</strong></p>
	<p>A mobile-first community operating system for conversation, events, decisions, resources, and real-time audio.</p>
</div>

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)
![LiveKit](https://img.shields.io/badge/Audio-LiveKit-111827)
![License](https://img.shields.io/badge/license-private-lightgrey)

</div>

## What is Chautari?

Chautari is a shared digital gathering place for neighborhoods, clubs, schools,
NGOs, sports teams, volunteer groups, professional communities, and other
legitimate communities.

The product is intentionally not a social-media clone. Each community gets its
own focused space for members to communicate, coordinate activities, make
decisions, and stay connected.

The community is the experience: the active Primary Community determines the
dashboard context, name, and visual identity shown to the member.

## Product Surface

- Community creation and selection
- Supabase email authentication and verification
- Community profiles, visibility, and membership
- Membership roles: Admin, Moderator, and Member
- Approval-aware access for unapproved members
- Posts with media-oriented composition tools
- Community events and calendar navigation
- Poll creation with multiple choices
- Community chat and group conversations
- Real-time community audio calls through LiveKit
- Invite links with approval, expiry, and usage settings
- English and Nepali interface labels
- Community settings and translator utility

## Access Model

Chautari separates global account identity from community membership. A user can
have a different role, nickname, approval state, and permission set in each
community.

| Membership state | Read posts | Chat | Audio calls | Create content |
| --- | ---: | ---: | ---: | ---: |
| Approved Admin | Yes | Yes | Yes | Yes |
| Approved Moderator | Yes | Yes | Yes | Yes |
| Approved Member | Yes | Yes | Yes | Permission-based |
| Unapproved | Yes | No | No | No |
| Removed, Banned, or Left | No active access | No | No | No |

The client only reflects these rules for user experience. Supabase policies and
the server-side LiveKit token function remain the authorization boundary.

## Technology

| Layer | Technology |
| --- | --- |
| Client | Flutter, Dart, Material components |
| Authentication | Supabase Auth |
| Database | Supabase Postgres |
| Server functions | Supabase Edge Functions and Deno |
| Realtime audio | LiveKit Cloud or self-hosted LiveKit |
| File selection | `file_picker` |
| Configuration | `flutter_dotenv` and Dart defines |
| Targets | Android and iOS |

## Repository Layout

```text
lib/
	app.dart                         Application shell and theme
	main.dart                        Flutter entry point
	components/                      Shared UI components and composers
	config/                          Environment and development auth config
	pages/                           Auth, community, content, chat, and call screens
	routes/                          Named application routes
	services/                        Supabase and LiveKit service boundaries
	styles/                          Page-specific style constants
supabase/
	migrations/                      Postgres schema and supporting policies
	functions/livekit-token/         Secure LiveKit token endpoint
android/                           Android runner and permissions
ios/                               iOS runner and permissions
test/                              Flutter widget tests
```

## Requirements

Install the following before starting:

- Flutter 3.x with Dart 3.12 or newer
- Android Studio and an Android SDK for Android development
- Xcode for iOS development on macOS
- A Supabase project for authenticated development
- Supabase CLI for migrations and Edge Functions
- A LiveKit Cloud project or a local LiveKit server for audio calls

Verify the Flutter toolchain:

```bash
flutter doctor
```

## Quick Start

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure Flutter

Copy the environment template:

```bash
cp .env.example .env
```

Set the Supabase values in `.env`:

```dotenv
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

Never place LiveKit API keys or secrets in this file. The Flutter client only
receives a short-lived token and the LiveKit server URL from the Edge Function.

### 3. Apply the database schema

Link the project and apply migrations using the Supabase CLI:

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase db push
```

### 4. Run the app

Debug builds use development authentication by default. To exercise real
Supabase users and membership authorization:

```bash
flutter run --dart-define=USE_MOCK_AUTH=false
```

For ordinary UI iteration:

```bash
flutter run
```

## Real-Time Audio Calls

Audio calls use the official `livekit_client` Flutter SDK. The call room is
- `polls` and poll options for community decisions
- `invitations` and invitation uses for controlled onboarding
- `primary_switch_log` for Primary Community switch limits

Membership is deliberately not duplicated on the global profile. This keeps
roles and approval states scoped to `(user_id, community_id)`.

## Development Commands

```bash
# Format Dart code
dart format lib test

# Analyze the application
flutter analyze

# Run widget tests
flutter test

# Run a release build check
flutter build apk --debug
```

## Engineering Principles

- Keep the current community context explicit.
- Enforce authorization on the backend, not only in Flutter widgets.
- Preserve the distinction between joined and approved membership.
- Keep the ordinary member experience simple and mobile-first.
- Use the existing service and route boundaries before adding abstractions.
- Prefer real-time provider events over polling for live collaboration features.
- Never commit secrets, service-role keys, or LiveKit credentials.

## Security Notes

- `SUPABASE_ANON_KEY` is a client configuration value; service-role keys are not.
- `LIVEKIT_API_KEY` and `LIVEKIT_API_SECRET` belong only in Supabase secrets.
- LiveKit access tokens are short-lived and scoped to one community room.
- The client must be treated as untrusted input.
- Database Row Level Security should remain enabled for protected tables.
- Do not expose the private community leader identity to ordinary members.

## Project Documents

- [`PROJECT.md`](PROJECT.md): product intent, scope, and non-goals
- [`RULES.md`](RULES.md): locked business rules and permission contract
- [`ARCHITECTURE.md`](ARCHITECTURE.md): entities, boundaries, and state machines
- [`AGENT.md`](AGENT.md): contribution and coding guidance for this repository

## Status

Chautari is under active development. The Flutter application, Supabase
foundation, community flows, and LiveKit client/token path are present. Before a
production release, configure production authentication, RLS verification,
LiveKit infrastructure, push notifications if required, observability, and
device-level audio QA.

<div align="center">
	<sub>Built for communities that have something worth gathering around.</sub>
</div>
# chautari

## Community audio calls

Audio calls use the official `livekit_client` SDK. The Flutter app never
contains LiveKit API credentials. A Supabase Edge Function at
`supabase/functions/livekit-token` validates the authenticated user's
membership and only issues a short-lived token to an `APPROVED` member.

Before testing real calls:

1. Create a LiveKit Cloud project or run LiveKit locally.
2. Set these Edge Function secrets, never in `.env` or Dart:

	```sh
	supabase secrets set \
	  LIVEKIT_URL=wss://your-project.livekit.cloud \
	  LIVEKIT_API_KEY=your-livekit-key \
	  LIVEKIT_API_SECRET=your-livekit-secret
	```

3. Deploy the function:

	```sh
	supabase functions deploy livekit-token
	```

4. Run Flutter with real Supabase authentication:

	```sh
	flutter run --dart-define=USE_MOCK_AUTH=false
	```

The current repository does not yet configure FCM/APNs or a server-side call
invite webhook, so background push notifications and lock-screen ringing are
not included. The in-app call entry point and LiveKit connection require a
real authenticated Supabase user and an approved membership; mock auth is
rejected for calls.

To test two participants, sign in with two approved accounts on separate
devices or emulators, select the same primary community, open Chat, and tap
the call button on both devices. Participant joins, leaves, mute state,
speaking state, reconnecting, and duration are driven by LiveKit room events.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
