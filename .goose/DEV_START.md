# Developer Kickoff (Rails 8 + Hotwire-native)

This repo is currently bootstrapping a new Rails app. The goal is a Hotwire-native multiplayer chess app: **Slim views + importmap + Turbo + Stimulus**, with the server enforcing chess rules.

## Decisions (locked)
- Rails: latest stable **Rails 8**
- Views: **Slim** (`slim-rails`)
- JS: **importmap** (no bundler)
- UX: Hotwire-first (Turbo Streams + small Stimulus controllers)
- Serialization: **FEN** as canonical game state
- Auth: Rails built-in auth approach now; can swap to Devise later

## Local prerequisites
- Ruby (compatible with Rails 8)
- Bundler
- Postgres running locally (or via Docker)

### Postgres quick start
- macOS (Homebrew): `brew services start postgresql` (or your installed Postgres formula)
- Docker (one-off): `docker run --name chess-postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16`

## Bootstrap checklist (Back-end)
1. Scaffold Rails app at repo root (preserve `.git/` and `.github/`).
2. Configure database, run `bin/rails db:prepare`.
3. Add gems and bundle:
   - `rspec-rails`
   - `slim-rails`
   - RuboCop stack (optional early)
4. Add a root route and a basic home page.
5. Add CI workflow to run RSpec (and lint if enabled).

## Auth checklist (Back-end + Architect)
- Target: a `current_user` and `require_login!` that controllers can use.
- Prefer minimal Rails-native auth:
  - `User` model with `email` + `password_digest`
  - `has_secure_password`
  - Sessions controller storing `session[:user_id]`
- This structure is easy to swap to Devise later.

## How to work
- Use the feature docs in `.goose/features/` as the task source of truth.
- Keep controllers thin; add a transaction boundary service for moves (later milestone).
- Favor fast unit tests for `app/domains/chess`.

## What to run locally (once scaffolded)
- Server: `bin/rails s`
- Specs: `bundle exec rspec`
- DB: `bin/rails db:prepare`
