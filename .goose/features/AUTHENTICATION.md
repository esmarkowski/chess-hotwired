# AUTHENTICATION

## Summary
Add basic user management using Rails’ built-in authentication tooling (Rails 8), sufficient to identify an actor and enforce side ownership/turn-taking server-side.

## Context
- Source plan: `.goose/PLAN.md` (Epic A + prerequisites for move enforcement)
- Decision: Use Rails built-in authentication now; Devise can replace later.
- Approach: Rails-native `User` + sessions (email/password via `has_secure_password`).
- Acceptance criteria:
  - Users can sign up/sign in/sign out.
  - Requests have a reliable `current_user` (or equivalent).
  - Games/moves can enforce “player owns side” based on authenticated user.
  - Auth is covered by at least a smoke request spec.

## Tasks
- [x] AUTH_001: Confirm Rails 8 auth approach + generators to use
  - Owner: Architect
  - Dependencies: [SETUP_001]
  - Status: done
  - Notes: Prefer the standard Rails generator approach so swapping to Devise later is straightforward.
- [x] AUTH_002: Implement authentication scaffolding (User model + sessions)
  - Owner: Back-end
  - Dependencies: [AUTH_001]
  - Status: done
- [x] AUTH_003: Add authorization helpers for controllers (e.g., `require_login!`)
  - Owner: Back-end
  - Dependencies: [AUTH_002]
  - Status: done
- [ ] AUTH_004: Add RSpec request specs for sign-in and access control
  - Owner: QA
  - Dependencies: [AUTH_003, SETUP_002]
  - Status: todo

## Risks / Questions
- Architect: Should games support guest players via signed tokens, or require accounts from day 1?

## Implementation notes
- Keep auth minimal: the primary requirement is a reliable actor identity for move enforcement.
- Prefer an email/password `User` model plus a session-backed `current_user`; this is easy to migrate to Devise later.

## History
- 2026-01-07: Created by Project Manager subagent
