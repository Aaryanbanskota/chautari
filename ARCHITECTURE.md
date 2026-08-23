# ARCHITECTURE.md — Data Model & State Machines

This translates RULES.md into entities, relationships, and state machines.
It is implementation-guidance, not a locked contract — RULES.md still wins on
any conflict. Field lists are illustrative, not exhaustive schemas.

---

## 1. Core Entities

### User (Individual Account) — global, one per person
```
User {
  id
  username
  email (verified: bool)
  password_hash
  global_profile { display_name, avatar, ... }
  account_settings { ... }
  primary_community_id  -> Community.id (nullable)
  primary_switch_log[]   // timestamps, for rolling-24h rate limit
  created_at
}
```
Never store role, nickname, or approval status here — see Membership.

### Community — one per community
```
Community {
  id
  name
  logo_url
  description
  address
  category (nullable)
  visibility: PUBLIC | PRIVATE
  terms_file_url (nullable)
  admin_user_id       -> User.id (nullable during recovery states)
  moderator_user_id    -> User.id (nullable — 0 or 1 only)
  join_code_current { code, created_at }
  join_code_previous { code, expires_at } (nullable)
  join_code_changes_today: int, last_change_reset_at
  community_leader_id  // private, derived from admin_user_id, never exposed
  lifecycle_state: ACTIVE | ADMIN_TRANSFER_PENDING | ADMIN_SUCCESSION_PENDING
                   | ADMIN_RECOVERY_PENDING | DELETION_PENDING | PERMANENTLY_DELETED
  approved_member_count (denormalized, for billing threshold)
  billing_state: FREE | ACTIVE_PAID | OVERAGE_UNPAID
  created_at
}
```

### Membership — join table, one per (User, Community) pair
```
Membership {
  id
  user_id        -> User.id
  community_id   -> Community.id
  role: ADMIN | MODERATOR | MEMBER
  nickname (community-specific, nullable)
  status: UNAPPROVED | APPROVED | REMOVED | BANNED | LEFT
  permissions {}          // per-community override, if configurable
  joined_at
  approved_at (nullable)
  status_changed_at
  status_changed_by (nullable) -> User.id
}
```
This is where all per-community state lives — never on `User`.

### Invitation
```
Invitation {
  id
  community_id -> Community.id
  created_by   -> User.id (Admin or Moderator only)
  created_at
  expires_at
  max_uses
  current_uses
  status: ACTIVE | REVOKED | EXPIRED
  used_by[]    // list of {user_id, used_at}
}
```
Renewal mutates `expires_at` and `status` only — never `current_uses` or `max_uses`.

### AdminTransfer / SuccessionOffer
```
AdminSuccessionOffer {
  id
  community_id
  type: VOLUNTARY_TRANSFER | FORCED_SUCCESSION
  from_admin_user_id
  to_moderator_user_id
  offered_at
  expires_at        // now + 10 days for FORCED_SUCCESSION; no timer needed
                     // for VOLUNTARY_TRANSFER unless product wants one
  status: PENDING | ACCEPTED | DECLINED | EXPIRED
}
```

### Report / Offense
```
Report {
  id
  reporter_user_id
  target_type: COMMUNITY | POST | MEMBER | OTHER
  target_id
  community_id
  created_at
  status: PENDING_REVIEW | REVIEWED
}

Offense {
  id
  community_id
  source_report_id (nullable)
  severity: NORMAL | SERIOUS | CRITICAL
  reviewed_by  -> SuperAdmin user
  evidence[]
  reviewed_at
  appeal_status: NONE | REQUESTED | UPHELD | OVERTURNED
}
```
Only `Offense` rows with `severity = CRITICAL` count toward the >10 threshold.
`Report` rows never directly count.

### Content Entities (Post, Comment, Event, Poll, PollOption, Vote, File,
Notification, ChatMessage/Channel)
Each carries `community_id` and `created_by -> User.id`, and inherits
visibility/interaction rules from the author's Membership status
(Unapproved = read-only).

---

## 2. Key Relationships

```
User 1 ── * Membership * ── 1 Community
User 1 ── * Invitation (as creator)
Community 1 ── * Invitation
Community 1 ── * Post/Event/Poll/File/Notification
Community 1 ── 0..1 AdminSuccessionOffer (active at a time)
Community 1 ── * Report ── 0..1 Offense
```

- A `Community.admin_user_id` always resolves through a Membership with
  `role = ADMIN`, so ownership and membership never drift apart.
- Enforce **exactly one** Membership with `role = ADMIN` per community, and
  **at most one** with `role = MODERATOR`, at the database/constraint layer,
  not just application logic.

---

## 3. State Machines

### 3.1 Membership Status
```
        join
         │
         ▼
   UNAPPROVED ──approve──► APPROVED
         │                    │
      leave/remove          leave/remove/ban
         │                    │
         ▼                    ▼
  LEFT / REMOVED         LEFT / REMOVED / BANNED
```
- `REMOVED` and `LEFT` → rejoin allowed → re-enters at `UNAPPROVED`.
- `BANNED` → rejoin blocked until an explicit unban transitions back to a
  rejoinable state.

### 3.2 Community Lifecycle
```
ACTIVE
  │ (Admin voluntarily transfers)
  ├──► ADMIN_TRANSFER_PENDING ──accept──► ACTIVE (new admin)
  │                             └decline/timeout─► ACTIVE (unchanged, offer voided)
  │
  │ (Super Admin force-removes Admin, Moderator exists)
  ├──► ADMIN_SUCCESSION_PENDING ──accept (≤10d)──► ACTIVE (moderator → admin)
  │                               └no response (10d)─► DELETION_PENDING
  │
  │ (Super Admin force-removes Admin, no Moderator exists)
  ├──► ADMIN_RECOVERY_PENDING ──Super Admin appoints──► ACTIVE (new admin)
  │
  └─ (Critical offense threshold / other platform action)
       ──► DELETION_PENDING ──30 days, no recovery──► PERMANENTLY_DELETED
                             └─Super Admin/eligible party recovers──► ACTIVE
```
- `DELETION_PENDING` freezes new activity as appropriate but never deletes
  data — data deletion only happens on the transition to
  `PERMANENTLY_DELETED`.

### 3.3 Join Code Rotation
```
State: { current: {code, created_at}, previous: {code, expires_at} | null }

on regenerate():
  if changes_today >= 2: reject
  previous := current with expires_at = now + 7d   // old previous, if any, is discarded/invalidated now
  current  := new_code
  changes_today += 1
```
At most 2 live codes at any moment; the math above enforces that a third
regeneration in a day is simply rejected, and a second regeneration in the same
day immediately drops the oldest "previous" code rather than stacking a third.

### 3.4 Invitation
```
ACTIVE ──(current_uses reaches max_uses)──► EXPIRED
ACTIVE ──(expires_at passed)──► EXPIRED
ACTIVE ──(creator/admin revokes)──► REVOKED
EXPIRED/REVOKED ──renew (extend expires_at only)──► ACTIVE (if not REVOKED)
```

### 3.5 Overage / Billing
```
FREE (<=500 approved) ──501st approval attempt──► OVERAGE_UNPAID
OVERAGE_UNPAID: existing members/functionality unaffected; new approvals blocked
OVERAGE_UNPAID ──payment succeeds──► ACTIVE_PAID (approvals unblocked)
```

### 3.6 Offense Accumulation
```
Report (PENDING_REVIEW) ──Super Admin review──► REVIEWED
REVIEWED ──severity=CRITICAL──► Offense recorded (counts toward threshold)
REVIEWED ──severity=NORMAL/SERIOUS──► no threshold impact
Offense count > 10 (CRITICAL only) ──► triggers Super Admin deletion review
                                        (not automatic deletion)
```

---

## 4. Rate Limits to Enforce Server-Side (not just UI)

| Action | Limit | Window |
|---|---|---|
| Join code regeneration | 2 | per calendar day, per community |
| Primary community switch | 5 | rolling 24 hours, per user |
| Forced-succession acceptance | 1 window | 10 days from offer |
| Community deletion recovery | 1 window | 30 days from DELETION_PENDING |
| Invitation default lifetime | — | 1 month from creation unless overridden |

---

## 5. Dynamic Branding Implementation Note

The client's "app shell" (name, logo, theme) should be derived at session/
context-load time from `User.primary_community_id → Community.{name, logo}`,
not hardcoded to a platform brand. When `primary_community_id` is null or
points to an inaccessible/deleted community, fall back to a neutral
"Community Selection" shell — never a broken or platform-branded dashboard
(per RULES.md §11).

## 6. Backend: Supabase (Postgres)

**Stack decision:** Supabase — Postgres + Auth + Storage + Realtime.

### 6.1 Schema mapping
Each entity in §1 maps to a Postgres table of the same name (snake_case).
Recommended physical notes:
- `users` — mirror of `auth.users` via a `profiles` table keyed on
  `auth.uid()`; never put per-community fields here (§13/§1 above).
- `memberships` — composite unique constraint on `(user_id, community_id)`.
  Enforce "exactly 1 Admin, max 1 Moderator per community" with a partial
  unique index, e.g.:
  `CREATE UNIQUE INDEX one_admin_per_community ON memberships (community_id) WHERE role = 'ADMIN';`
  `CREATE UNIQUE INDEX max_one_moderator_per_community ON memberships (community_id) WHERE role = 'MODERATOR';`
- `communities.community_leader_id` — never exposed via any RLS policy to
  non-admin roles; consider omitting it from the default `select` policy
  entirely and exposing it only through a `security definer` function callable
  by the current Admin.
- Use Postgres `enum` types for `lifecycle_state`, `membership.status`,
  `invitation.status`, `offense.severity` — keeps state machines honest at the
  DB layer instead of only in app code.

### 6.2 Row Level Security (RLS) — this is where most rules get enforced
RLS is the natural place to encode "current community context" permission
checks (RULES.md §13), because it runs server-side regardless of what the
Flutter client sends:

- **Membership-status gating**: policies on `posts`, `events`, `polls`, `chat`
  read/write should check the caller has a `memberships` row for that
  `community_id` with `status = 'APPROVED'` (write) or
  `status IN ('APPROVED','UNAPPROVED')` (read-only, per §3).
- **Role gating**: mutation policies (approve member, change join code, create
  invitation, force posts pinned, etc.) should check
  `role IN ('ADMIN','MODERATOR')` on the caller's own membership row for that
  community — never trust a role claim from the client.
- **Private community visibility**: `communities` select policy should only
  return full rows to members; non-members of a `PRIVATE` community get
  nothing back from a direct query (discovery endpoint handles the "basic
  info only" public-preview case from RULES.md §10 separately, via a
  restricted view/RPC).
- **Super Admin bypass**: give the Super Admin role a separate Postgres role
  or a `is_super_admin()` check that bypasses community-scoped RLS for
  moderation/offense/deletion actions — don't route Super Admin actions
  through the same policies as community members.

### 6.3 Auth
- Supabase Auth handles email verification natively — maps directly onto
  RULES.md §2 (verify email → account verified → proceed).
  The same "email confirmation" pattern can be reused for the community
  creation confirmation step (§2) via a signed one-time link/RPC rather than
  Supabase Auth itself, since it's confirming an action, not creating a login.

### 6.4 Storage
- Buckets: `community-logos`, `community-terms`, `community-files`,
  `post-media`. Apply bucket-level policies mirroring the membership/role
  checks above (e.g., only Admin/Moderator can write to `community-terms`).

### 6.5 Realtime
- Use Supabase Realtime for chat messages and live notification delivery.
  Scope subscriptions per `community_id` channel so a Flutter client only
  subscribes to its **current** community context, not all 100 possible
  communities at once (see §6 Flutter notes in AGENT.md).

### 6.6 Rate limits (§4 table) at the DB layer
Rules like "2 join-code changes/day" and "5 primary-switches/rolling-24h"
should be enforced in a Postgres function/trigger (checking timestamps in a
log table), not only in Flutter — client-side checks are UX sugar only.

## 7. Global vs. Community API/Context Separation

Recommend two logical scopes in the API/session layer:

- **Global scope**: `/me`, `/me/communities`, account settings, auth — keyed
  off `User.id` only.
- **Community scope**: everything else (posts, chat, events, polls, members,
  notifications, settings) — always keyed off `(User.id, Community.id)` via
  the current Membership, and permission-checked against that Membership's
  `role` + `status`, never against any global field.

This mirrors RULES.md §13 and prevents role/permission leakage across
communities.
