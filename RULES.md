# RULES.md — Locked Business Rules (V1)

This file is the single source of truth for business logic. Every rule below has
been explicitly decided. Where a rule below conflicts with an assumption made
elsewhere (code, comments, prior drafts), **this file wins**. If a needed rule is
genuinely missing, ask — do not silently invent one (see AGENT.md).

Status legend: 🔒 = locked decision. ⚠️ = explicit non-goal / deferred to later.

---

## 1. Account Model

- 🔒 Every person has exactly **one Individual Account** (Username/User ID,
  email, password, global profile, global settings).
- 🔒 One Individual Account can join **up to 100 Communities**.
- 🔒 Role, nickname, approval status, and permissions are **per-membership**,
  never on the global User record. The same user can be Admin in Community A
  and a plain Member in Community B simultaneously.
- 🔒 A person must have a verified Individual Account **before** they can create
  or join a community. No anonymous community creation.

## 2. Registration & Verification

- 🔒 Individual registration: Username/User ID, Email, Password, Confirm
  Password → submit → confirmation email → user confirms → account verified →
  user proceeds to Join Community flow.
- 🔒 **Community User ID field is auto-filled from the logged-in session.**
  There is no editable "create a community for someone else" field in V1.
- 🔒 Community creation form: Community Name, Logo (optional), Description,
  Terms & Conditions file (optional), Address, Category (optional).
- 🔒 Submitting the community form does **not** create the community
  immediately. A confirmation email goes to the logged-in creator; only after
  they confirm does the community get created, with them as Admin.

## 3. Joining vs. Approval (two different states — never conflate)

- 🔒 Joining methods: (A) Community Join Code, (B) Invitation URL, (C) Public
  Discovery (public communities only).
- 🔒 Private communities are never publicly discoverable.
- 🔒 On join, a member starts **Unapproved**:
  - CAN: read all posts, view community info.
  - CANNOT: fully interact, message, or use approval-gated features.
- 🔒 Admin (or delegated Moderator) approves → member becomes **Approved** and
  gets normal role-based functionality.
- 🔒 Membership status lifecycle: `UNAPPROVED → APPROVED → REMOVED | BANNED | LEFT`

## 4. Membership Exit States

| State | Meaning | Can rejoin? | Content on exit |
|---|---|---|---|
| **Left** | Voluntary exit | Yes, normally | Remains, unless moderated |
| **Removed** | Admin/Mod removed them | Yes — re-enters as **Unapproved** | Remains, unless moderated |
| **Banned** | Admin/Mod banned them | **No**, until unbanned | Remains, unless moderated |

- 🔒 Banning and unbanning is an Admin/Moderator action.
- 🔒 Content is never auto-deleted on exit; only explicit moderation removes it.

## 5. Community Roles

- 🔒 Exactly **1 Admin** per community. Highest authority: settings, members,
  Moderator, posts, events, polls, invitations, join code, permissions.
- 🔒 **Maximum 1 Moderator** per community (hard cap). A community may
  temporarily have **0 Moderators** — this is a valid, non-emergency state.
- 🔒 Members: normal participants; permissions configurable per community.

## 6. Admin Removal & Succession

- 🔒 **Only the Platform Super Admin can forcibly remove an Admin.** Moderators
  and Members cannot remove/kick an Admin. (Community-driven voting to remove
  an Admin is ⚠️ explicitly deferred, not V1.)
- 🔒 Forced removal path:
  1. Super Admin removes Admin.
  2. If a Moderator exists: they get a **10-day window** to accept becoming
     Admin.
     - Accept → Moderator becomes Admin immediately.
     - No response in 10 days → community enters deletion pipeline (§8).
  3. If **no Moderator exists** at removal time: community enters
     **Admin Recovery / Ownership Recovery** state (not the deletion pipeline).
     Super Admin appoints/assigns a new Admin from eligible approved members.
- 🔒 Voluntary ownership transfer (separate from forced removal):
  - Admin → initiates transfer → Moderator → **must explicitly accept** →
    Moderator becomes Admin.
  - Never silent/automatic. No acceptance = no transfer.

## 7. Community Lifecycle States

```
ACTIVE
  → ADMIN_TRANSFER_PENDING        (voluntary transfer awaiting acceptance)
  → ADMIN_SUCCESSION_PENDING      (forced removal, Moderator has 10 days)
  → ADMIN_RECOVERY_PENDING        (forced removal, no Moderator existed)
  → DELETION_PENDING              (30-day recovery window)
  → PERMANENTLY_DELETED
```

- 🔒 A community is **never hard-deleted immediately**. Entering
  `DELETION_PENDING` freezes normal activity as appropriate but **preserves all
  data** for the full 30-day recovery window.
- 🔒 Only after the 30 days elapse with no recovery does the community become
  `PERMANENTLY_DELETED`.

## 8. Community Identifiers

Two distinct IDs — never confuse or expose one as the other:

- **Community ID / Join Code** — public, shareable, used to join.
  - 🔒 Can be regenerated **max 2 times per day**.
  - 🔒 Only the **current code + one immediately-previous code** are ever valid
    simultaneously. Regenerating a second time in the same day immediately
    invalidates the first "previous" code (never 3 live codes at once).
  - 🔒 A previous code stays valid for **up to 7 days** unless the Admin
    manually terminates it earlier.
- **Community Leader ID** — private, platform-generated, tied to the current
  Admin's Individual User ID.
  - 🔒 Never shown to or usable by normal members.
  - 🔒 Automatically re-points to the new Admin whenever ownership changes.

## 9. Invitation Links

- 🔒 Creatable by Admin or Moderator.
- 🔒 Default lifetime: **1 month** from creation.
- 🔒 An invitation **can simultaneously** be one-time-use **and** have an
  expiration date — this is the most common/recommended configuration, not a
  contradiction.
- 🔒 Once max uses is reached (e.g., 1/1), the invite auto-expires regardless
  of its expiration date.
- 🔒 **Renewal only extends the expiration date.** It never resets the used
  count. A used-up one-time invite stays used-up after renewal; create a new
  invite instead.
- 🔒 Track per invitation: creator, community, created date, expiration,
  max uses, current uses, active/revoked status, who used it.

## 10. Community Types & Visibility

- 🔒 **Public**: discoverable in community search.
- 🔒 **Private**: never appears in discovery; join only via Join Code or
  Invitation URL.
- 🔒 Non-members (even for public communities) see only: logo, name,
  description, address, category. No feed/content preview, no
  social-media-style public page.

## 11. Primary Community

- 🔒 Exactly one community can be marked Primary at a time.
- 🔒 Primary Community determines **only**: which community dashboard opens on
  login and which community's name/logo the whole app adopts. It is **not**
  related to role, ownership, or "favorite" status.
- 🔒 Max **5 primary-community switches per rolling 24-hour window** (not a
  midnight reset — prevents a 23:59/00:01 double-allowance exploit).
  - 6th attempt in the window → hard block with a clear message
    ("you've reached today's switch limit").
- 🔒 If the current Primary Community becomes inaccessible (deleted,
  permanently deleted, or the user was removed/banned from it), the user is
  routed to **Community Selection**, never into a broken/blank dashboard. If
  they have zero communities left, show the empty/join state.
- 🔒 No large persistent community switcher on the main dashboard. Switching
  lives at: Dashboard → Settings → Communities → Select Community.

## 12. Dynamic App Branding

- 🔒 The app's displayed name and logo follow the user's **current Primary
  Community**, not the platform brand. Changing Primary Community immediately
  reskins the app's identity.
- 🔒 The global platform brand must not dominate the UI; it is infrastructure,
  not the product the user perceives.

## 13. Global vs. Community Context (architectural separation)

- **Global Account Context**: identity, email, password, global profile,
  account settings, list of joined communities.
- **Current Community Context**: current community, its logo/name, the user's
  role & nickname *in that community*, permissions, posts, events, polls,
  chat, members, notifications, community settings.
- 🔒 Never store community-specific fields (role, nickname, approval status)
  on the global User record — they belong to the Membership entity.

## 14. Content Features (Posts, Chat, Events, Polls, Files, Notifications)

- 🔒 Posts: text + media, comments/replies, reactions (if implemented),
  reporting. Admin announcements get stronger visual priority than normal
  posts. Unapproved members can read but not interact.
- 🔒 Chat: dedicated section; V1 = messaging + group conversations + **audio**
  calls only. ⚠️ Video calling is explicitly deferred.
- 🔒 Events: view, view details, register. Examples: cleanups, meetings, blood
  donation drives, sports events, workshops, festivals, volunteering.
- 🔒 Polls: question, multiple choices, voting, closing date, results;
  create/vote permissions configurable per community.
- 🔒 Files/Resources: documents, rules, forms, notices. The optional Terms &
  Conditions file uploaded at community creation becomes part of this area.
- 🔒 Rules/Terms acceptance is never forced if no rules were configured for
  that community.
- 🔒 Notifications are split into **global account notifications** vs.
  **current-community notifications** — never merged into one undifferentiated
  stream.

## 15. Platform Super Admin & Moderation

- 🔒 Super Admin is platform-level, distinct from any Community Admin.
  Responsibilities: cross-community moderation, serious-violation review,
  policy enforcement, community deletion authority, user safety.
- 🔒 Reporting targets: community, post, member, other content. Reports are
  triaged into severity tiers: **Normal / Serious / Critical**.
- 🔒 A raw user report is **not** an offense. The pipeline is:
  `Report → Review → Decision → Severity assigned → (if Critical) Offense recorded`
- 🔒 Only **confirmed Critical offenses** (post-review) count toward the
  platform threshold.
- 🔒 **More than 10 confirmed Critical offenses** may trigger Super Admin
  review/deletion — this is a trigger for review, not an automatic deletion
  action, and it is never based on raw/unreviewed report counts.
- 🔒 Offense records must retain: timestamp, evidence, review status, and
  support an appeal/recovery path where applicable.

## 16. Monetization / Overage

- 🔒 Free tier: up to **500 approved members** per community.
- 🔒 Crossing 500 approved members → community enters **Payment Required /
  Overage** state, not immediate restriction or deletion:
  - Existing members and existing functionality continue uninterrupted.
  - **New member approvals are paused** until payment succeeds.
  - Admin receives recurring billing notifications.
  - On successful payment → approvals unlock again.
- 🔒 Individual members are never charged; billing is community/Admin-side
  only.

## 17. Admin Analytics

- 🔒 Analytics (approved/pending member counts, active members, posts,
  engagement, events, poll participation, reports, growth) live in a
  **separate admin area**, never as the default member-facing dashboard.
  The member experience stays simple regardless of backend sophistication.

---

## Rules an implementer must never violate

1. Primary Community ≠ ownership, highest role, or "favorite." It is purely
   "what opens on login + what the app looks like."
2. Never expose the Community Leader ID to normal members; never confuse it
   with the (public) Join Code.
3. Never put community-specific role/nickname data on the global User record.
4. Joining a community is never the same event as being approved into it.
5. Public communities are discoverable; private ones never are, regardless of
   how the join mechanism is reached.
6. Never hard-delete a community or its data immediately — always route
   through the 30-day `DELETION_PENDING` state first.
7. Never let more than 2 join-code changes happen per day, and never let more
   than 2 codes (current + one previous) be simultaneously valid.
8. Never reset an invitation's use-count on renewal — renewal only touches
   expiration.
9. Never build member-driven Admin removal/voting in V1 — only the Super Admin
   can force-remove an Admin.
10. Never add video calling, multiple Moderators, or a public marketing-style
    community page — all explicitly out of scope for V1.
