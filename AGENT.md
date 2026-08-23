# AGENT.md — How to work on this project

You are building/maintaining **Chautari**, the Community Operating System
described in PROJECT.md, RULES.md, and ARCHITECTURE.md. Read those three files
before writing any code that touches accounts, communities, membership,
roles, invitations, join codes, billing, or moderation.

**Client stack: Flutter.** All UI/UX guidance in this file applies to a
Flutter app (iOS + Android). Keep this in mind for state management, offline
behavior, and navigation — see the Flutter-specific notes near the end of
this file.

## Reading order

1. **PROJECT.md** — product intent, what this is NOT, non-goals.
2. **RULES.md** — the locked business rules. Treat as a contract.
3. **ARCHITECTURE.md** — suggested entities/state machines implementing those
   rules. You may deviate on implementation details, but not on the rules
   themselves.

## Non-negotiables

Never write or generate code, copy, or UI that:

- Puts community-specific role/nickname/approval-status on the global `User`
  record instead of `Membership`.
- Treats "joined" and "approved" as the same event.
- Allows a community to have more than 1 Admin or more than 1 Moderator.
- Allows a Moderator/Member to force-remove an Admin (only Super Admin can).
- Exposes the private `community_leader_id` to non-Admin roles, or conflates
  it with the public Join Code.
- Immediately hard-deletes a community or its content — deletion always
  routes through the 30-day `DELETION_PENDING` state first.
- Resets an invitation's use-count on renewal.
- Lets more than 2 join-code regenerations happen per community per day, or
  more than 2 codes (current + one previous) be valid at once.
- Treats Primary Community as related to ownership/highest-role/favorite —
  it only controls default dashboard + app branding.
- Allows more than 5 primary-community switches per rolling 24h window.
- Auto-deletes a community from raw report counts without Super Admin review
  and a confirmed Critical-severity offense.
- Charges individual members directly (billing is community/Admin-side only).
- Adds video calling, multi-moderator support, or a public marketing-style
  community page — all out of scope for V1.

## When a rule seems to be missing

Do not guess and silently pick a behavior. Either:
1. Check RULES.md again — many edge cases are covered explicitly.
2. If genuinely absent, flag it back to the human rather than inventing
   product behavior. Small implementation details (button placement, exact
   error copy) are fine to decide; **business rules are not**.

## Design/UX guardrails

- Default UI stance: simple over powerful. A non-technical community admin
  must be able to use this without a manual.
- Never surface analytics/admin dashboards as the default member view — that
  lives in a separate admin area.
- Never build a persistent multi-community switcher on the main dashboard —
  switching lives under Settings → Communities.
- The Primary Community's name/logo should visually dominate the app shell;
  platform branding should be secondary/minimal.

## When building features, always ask "which context is this in?"

Every feature request falls into exactly one of:
- **Global Account Context** (auth, profile, settings, list of communities) —
  keyed only by `User.id`.
- **Current Community Context** (posts, chat, events, polls, members,
  notifications, community settings) — always keyed by
  `(User.id, Community.id)` through the active Membership, and permission-
  checked against that Membership's role + status.

If you can't tell which context a feature belongs in, that's a sign to ask
rather than assume.

## Suggested build order (if starting from scratch)

1. Auth + Individual Account (email verification flow).
2. Community creation + email-confirmation-gated creation.
3. Membership model (join, approve, roles, exit states) — get this right
   before building any feature that reads role/status.
4. Join Code + Invitation systems (rotation/expiry rules are easy to get
   subtly wrong — write tests against RULES.md §8–9 directly).
5. Admin succession/transfer/recovery state machine (RULES.md §6–7).
6. Primary Community selection + dynamic app branding shell.
7. Content features: Posts → Events → Polls → Chat → Files → Notifications.
8. Super Admin tooling: reports/offenses/severity review, billing/overage.
9. Admin analytics (separate area, last — not core to the member experience).

## Backend: Supabase — client-side implications for Flutter

- **Never trust client-side role/permission checks as the source of truth.**
  Flutter can hide/disable buttons based on cached role for UX, but every
  mutating action must rely on Supabase RLS to actually enforce it
  (ARCHITECTURE.md §6.2). Don't skip writing RLS policies because "the app
  already checks this."
- **Current Community Context as app state**: model this as a single
  observable/provider (Riverpod/Bloc/whatever is chosen) holding the active
  `community_id` + the caller's own membership row for it. Switching Primary
  Community should rebuild this provider, not patch fields ad hoc — that's
  what drives the dynamic app-branding reskin (theme, app name, logo) from a
  single source of truth.
- **Realtime subscriptions**: only subscribe to the Supabase Realtime channel
  for the *current* community context, and tear it down on switch — don't keep
  live subscriptions open for all of a user's up-to-100 communities.
- **Offline/caching**: cache the Global Account Context (profile, list of
  communities, primary community id) locally so the app can render *something*
  immediately on cold start before Supabase responds; the Current Community
  Context (posts/chat/etc.) can be fetched fresh per session.
- **Dynamic branding asset loading**: community logos come from Supabase
  Storage — cache the current community's logo locally so the app shell
  doesn't flash a blank/default logo on every launch or switch.

## Testing priorities

Given how many of these rules are edge-case-heavy, prioritize tests for:
- Join code rotation math (2/day cap, current+previous only, 7-day expiry).
- Invitation renewal never touching use-count.
- Membership re-entry rules (Left/Removed → Unapproved; Banned → blocked).
- Admin succession timers (10-day offer, no-moderator recovery path).
- 30-day deletion-pending → permanent-delete boundary (data must survive
  the window intact).
- Primary-switch rate limit as a genuine rolling 24h window, not a per-day
  counter that resets at midnight.
- Overage transition at the 501st approval, and that it blocks approvals only
  (not existing functionality).
