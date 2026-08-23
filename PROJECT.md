# PROJECT.md — Chautari (Community Operating System)

## App name

**Chautari.** In Nepali culture, a *chautari* is the communal resting place —
traditionally built around a tree — where the village gathers, talks, and
makes decisions together. It's a fitting name: the platform's whole premise is
giving every community its own version of that shared gathering space.

**Client**: Flutter (single codebase targeting iOS + Android; web is a
possible future target but not assumed for V1).

## What this is

A platform that lets **any type of community** — neighborhood, school group, club,
NGO, sports team, gaming community, religious group, college group, professional
group, business community, volunteer org, or any other legitimate group — get its
own affordable digital space without building a separate app or website.

> "Give every community its own digital home — simple, affordable, and easy to use."

This is **not** a social media clone, not a Discord clone, not a Facebook clone.
It is a **Community Operating System**: one platform, infinite community-branded
experiences running on top of it.

## The core pitch

> Create your community. Get its digital space instantly.

Instead of every community building auth, member management, posts, chat, events,
polls, notifications, roles, invitations, moderation, and analytics from scratch,
this platform gives them all of it immediately.

## The core differentiator (do not lose this)

The application's identity is **dynamic**, driven by the user's **Primary
Community**:

- Open the app → it looks, is named, and is branded as *your* community
  (its logo, its name), not as "PlatformName → your community."
- Switch your Primary Community → the whole app reskins to the new community.
- The global platform is infrastructure. The community is the experience.

This is the single most important product decision. Every design/engineering
decision should protect it — see RULES.md §Dynamic App Branding.

## Core account model (one sentence version)

One Individual Account can belong to up to 100 Communities, holds a different
role and nickname in each, and designates exactly one of them as Primary — which
determines what the app looks like when the user opens it.

## Business model

- Free for communities up to 500 approved members.
- Above 500 approved members: the **community/admin** pays, never individual
  members.
- Pricing is per-community, not per-user.

## UX principle

The backend can be sophisticated. The experience must not be:

- Simple, clean, fast, friendly, mobile-first.
- No enterprise-dashboard feel for ordinary members.
- A non-technical community admin must be able to run this without training.

## Non-goals for V1 (do not build these yet)

- Video calling (audio only for now, architected so video can be added later).
- Community-level voting/impeachment of an Admin (member-driven Admin removal).
- Multiple Moderators per community (hard-capped at 1 — see RULES.md).
- "Create a community on behalf of someone else" during registration.
- Public, unauthenticated marketing-style community pages/websites.
- Automatic community deletion from raw report counts.

## Companion documents

- **RULES.md** — the locked, unambiguous business rules. This is the contract.
  If code and RULES.md disagree, RULES.md wins until a human changes it.
- **ARCHITECTURE.md** — entities, relationships, and state machines implied by
  the rules.
- **AGENT.md** — how an AI coding agent should work on this repo day to day.
