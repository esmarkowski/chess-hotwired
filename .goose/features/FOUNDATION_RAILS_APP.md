# FOUNDATION_RAILS_APP

## Summary
Create the Rails application skeleton (no legacy code present) with baseline configuration suitable for a Turbo-first multiplayer app.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M0)
- Acceptance criteria:
  - `rails s` boots locally and renders a home page.
  - RSpec runs locally.
  - Domain code loads from `app/domains/chess` via Zeitwerk (no manual requires).

## Tasks
- [x] SETUP_001: Initialize Rails app (`rails new`) with SQLite, Turbo, and importmap
  - Owner: Back-end
  - Dependencies: []
  - Status: done
  - Notes: Use latest stable Rails (Rails 8) with **importmap** (no bundler) to stay Hotwire-native.
  - Command sketch (finalize during implementation): `rails new . -d sqlite3 --javascript=importmap`
- [x] SETUP_002: Add baseline gems (RSpec, rubocop optional) and configure generators
  - Owner: Back-end
  - Dependencies: [SETUP_001]
  - Status: done
  - Notes: Use **Slim** (`slim-rails`) for views.
- [x] SETUP_003: Create `app/domains/chess` namespace layout and Zeitwerk expectations
  - Owner: Architect
  - Dependencies: [SETUP_001]
  - Status: done
  - Notes: Decide module naming (`Chess` vs `Domains::Chess`) and file conventions.
- [x] SETUP_004: Add minimal root route + controller/view skeleton
  - Owner: Back-end
  - Dependencies: [SETUP_001]
  - Status: done

## Risks / Questions
- User: Confirm whether guest links are needed in addition to accounts (accounts are in-scope).

## Implementation notes
- Prefer keeping Hotwire defaults; avoid introducing a JS bundler unless necessary.
- Once Slim is added, convert key views/layouts to Slim early (application layout + home page) to establish conventions.

## History
- 2026-01-07: Created by Project Manager subagent
