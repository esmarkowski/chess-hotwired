# Multiplayer Chess (Rails) — PLAN

## 1) Problem Statement

Create a Rails-based multiplayer chess app where the **server is the source of truth**. The system must enforce chess rules (illegal moves, check, checkmate, stalemate), persist and export game state via a canonical serialization (recommended: **FEN**), and keep a realtime UI updated via Turbo Streams.

The codebase should keep responsibilities clean:
- Domain chess logic in `app/domains/chess` (value objects + rules).
- Rails controllers and models stay thin: authorization, persistence, broadcasting.
- RSpec covers the rules engine and key request flows.

Repo status: Core gameplay loop is implemented (auth, FEN/Position, basic move generation + king-safety filtering, persistence, move submission, legal-moves endpoint, Turbo/Stimulus UI). Special rules (castling/en-passant) and promotion UX are the primary remaining correctness/UX gaps.

Update (2026-01-07): Special rules (castling/en-passant) and promotion UX are implemented end-to-end, with after-commit Turbo broadcasts hardened via a job and RSpec coverage. Board-first UX is complete with options menu. CSS architecture refactored for proper Propshaft compatibility.

## Recent Completed Work (2026-01-07)

### Chess Board Styling & Asset Pipeline
- Created dedicated `chess.css` with proper board sizing (640x640px, responsive)
- Fixed Propshaft asset loading issues (separate stylesheet loading vs @import)
- Updated Slim layout with all three stylesheets: tailwind, application, chess
- Removed `application.html.erb` in favor of Slim-based layouts
- Board now properly centered and visible with checkerboard pattern

### Real-time Updates
- Fixed Turbo Stream broadcasts to use `broadcast_replace_to`
- Changed `MoveRecord` callback to use `perform_now` for immediate updates
- Fixed `MovesController` to return `head :ok` for turbo_stream format (no redirect)
- Moved DOM IDs to partials to prevent layout shifting during updates
- Pieces now update in real-time via ActionCable without page refresh

## Next Milestone: Enhanced Chess UI & Theming

Focus areas for the next iteration:

1) **Check Indicator**
   - Visual indicator when a king is in check
   - Should be clear but not distracting

2) **Improved Square Highlighting**
   - Replace solid backgrounds for `.square--legal` and `.square--selected`
   - Use tinted overlays that preserve original square color
   - Maintain clear distinction between light/dark squares

3) **Turn Indicator**
   - Show whose turn it is clearly
   - Position near the board without cluttering the interface

4) **Theme System**
   - SCSS variables for customizable color schemes
   - Support multiple themes (e.g., "ayu mirage", "standard")
   - Allow easy switching between themes
   - Theme should cover: board colors, piece colors, highlight colors, UI chrome

## Current State (As Implemented)

- Server is authoritative for move legality (turn + ownership + legal-move membership).
- Canonical game state is persisted as `games.fen` (FEN).
- `GET /games/:id/legal_moves?sq=` powers advisory highlights.
- Turbo Streams broadcast board/status/moves updates.

## Next Milestone: Board-First Game UI

1) Board dominates the page (desktop + mobile)
	- Board centered and takes up most of the available viewport.
	- Minimal “chrome”; avoid extra cards/padding that shrink the board.

2) Remove visible status block
	- No dedicated “status” section on the game page.
	- Keep server-truth status logic intact; the UI can reintroduce it later if desired.

3) Moves hidden behind an options menu
	- Moves panel is present but hidden by default.
	- A single options icon menu provides: Copy link, Copy FEN, Toggle moves.

4) Turbo Streams align with the new UI
	- Avoid broadcasting into missing DOM targets.
	- Continue broadcasting board and (optionally) moves so spectators stay in sync.

---

## 2) Assumptions & Constraints

### Assumptions
- Latest Rails 8 app scaffolded at repo root (preserving `.git/` + `.github/`).
- Hotwire-native approach: Turbo + Stimulus as first-class, minimal custom JS.
- Use **importmap** for JS (no bundler).
- Use **Slim** for server-rendered views.
- Use **SQLite** for development/test (no container required). Postgres can be reintroduced later if needed.
- There is an authenticated “actor” identity for move authorization (solution TBD early).

### Constraints
- **Server-truth**: clients may request legal moves for highlighting, but server validates every move submission.
- Canonical serialization: store `games.fen` (current position) as the single source of truth.
- Rules module API (domain surface area):
	- `legal_moves(position, from_sq, side:) -> [Move]` (legal-only)
	- `apply_move(position, move) -> position`
	- `in_check?(position, side:)`
	- `checkmate?(position, side:)`
	- `stalemate?(position, side:)`

### Open questions to close early
- Ruby version (paired with latest Rails 8).
- Authentication details (using Rails built-in auth now; can swap to Devise later).
- Move transport format: recommend **UCI** (`e2e4`, `e7e8q`) to avoid ambiguity.
- Special rules scope for v1: castling/en-passant/promotion now vs staged.

---

## 3) High-Level Approach / Architecture Options

### Option A — Domain-first + thin Rails (recommended)
Keep chess logic in a dedicated domain layer; Rails calls `Chess::Rules`.

Pros
- Easy to unit-test rules quickly (fast feedback).
- Clear security boundary: server enforcement centralized.
- Keeps ActiveRecord models small and maintainable.

Cons
- More structure up-front (value objects + services).

### Option B — Fat `Game` model
Push orchestration into ActiveRecord.

Pros: fewer files, familiar Rails pattern.

Cons: harder to test rules; persistence and domain logic blur.

**Recommendation**: Option A, with a transaction boundary service (e.g., `Games::ApplyMove`) used by controllers.

---

## 4) Major Workstreams / Epics

### Epic A — Rails App Scaffolding, Gems, and Bundling
**Description**: Create the Rails app, install gems, ensure CI runs specs.

**Intended outcome**
- Rails app boots locally; DB setup works; `bundle exec rspec` runs.

**Key work**
- Scaffold Rails app in repo root (preserve git).
- Add gems and run `bundle install`:
	- `rspec-rails` (tests)
	- `slim-rails` (Slim templates)
	- rubocop stack (team preference; e.g., `rubocop-rails-omakase` or `rubocop-rails`)
	- optional security: `brakeman`
	- UI: `tailwindcss-rails` (or alternative) and Hotwire defaults.
	- JS: keep **importmap** (no jsbundling) to stay Hotwire-native.
- CI pipeline (GitHub Actions): install deps, setup DB, run specs, run lint.

**Dependencies**: none

---

### Epic B — Canonical Serialization: FEN + `Chess::Position`
**Description**: Make FEN the canonical state representation.

**Intended outcome**
- `games.fen` fully describes the current game; can export/share at any time.

**Key work**
- `Chess::FEN` parse/serialize helpers (strict; validate fields).
- `Chess::Position` wraps FEN, provides read accessors (piece lookup, side-to-move, castling rights, en-passant, clocks).
- Decide canonical move representation inside the domain (`Chess::Move`), likely UCI-based.

**RSpec**
- FEN round-trip tests and validation fixtures.

**Dependencies**: Epic A

---

### Epic C — Modular Domain Layout + Stable `Chess::Rules` Surface
**Description**: Establish single-purpose classes and a stable rules façade.

**Intended outcome**
- Rails depends only on `Chess::Rules`; internals stay modular.

**Target structure**
```
app/
	domains/chess/
		position.rb        # wraps FEN, board accessors
		fen.rb             # parse/serialize helpers
		move.rb            # value object (from, to, promotion, flags)
		rules/
			generate_pseudo_moves.rb
			legal_moves.rb   # filters pseudo-moves by king-safety
			apply_move.rb
			check.rb
			endgame.rb
```

**Dependencies**: Epic B

---

### Epic D — Move Generation + Legality (King Safety)
**Description**: Implement pseudo-legal moves and filter them to legal moves.

**Intended outcome**
- `legal_moves(position, from_sq, side:)` excludes moves leaving king in check.

**Key work**
- Pseudo-moves per piece (pawn/knight/bishop/rook/queen/king).
- Attack/check detection primitives.
- Legal filter: simulate candidate move → reject if king attacked.
- Special moves staged:
	- phase 1: basic moves/captures
	- phase 2: castling, en-passant, promotion (each with specs)

**RSpec**
- Per-piece movement + edge cases.
- “cannot expose king” cases.

**Dependencies**: Epic C

---

### Epic E — Apply Move + FEN Update
**Description**: Apply a legal move to position; update FEN deterministically.

**Intended outcome**
- `apply_move(position, move)` produces correct next position/FEN.

**RSpec**
- Move application updates piece placement + metadata correctly.

**Dependencies**: Epic D

---

### Epic F — Check / Checkmate / Stalemate
**Description**: Implement endgame state checks.

**Intended outcome**
- `in_check?`, `checkmate?`, and `stalemate?` correct on canonical fixtures.

**RSpec fixtures**
- Fool’s mate, Scholar’s mate, stalemate position(s).

**Dependencies**: Epic D, Epic E

---

### Epic G — Persistence + Server-Side Enforcement (`MovesController#create`)
**Description**: Persist canonical FEN and enforce all constraints server-side.

**Intended outcome**
- Illegal/unauthorized/wrong-turn moves rejected; valid moves persist and broadcast.

**Implementation mapping (explicit)**
- Controller/service verifies:
	- player owns side
	- it’s their turn
	- submitted move ∈ `Chess::Rules.legal_moves(...)`
- Apply + persist:
	- update `games.fen`
	- create move record (optionally store `fen_after`)
- Update `games.status/result` when mate/stalemate.

**Data model (conceptual)**
- `games`: `fen` (canonical), `status`, `result`, player ownership, `lock_version` for concurrency.
- `moves`: submitted move (UCI), actor, optional `fen_after` for audit/rebuild.

**Dependencies**: Epic A, Epic E, Epic F

---

### Epic H — UI: Advisory Highlights + Status Banner + Turbo Streams
**Description**: Client asks server for legal moves; UI updates realtime.

**Intended outcome**
- Highlighting is advisory; server remains authoritative.

**Implementation mapping (explicit)**
- `GET /games/:id/legal_moves?sq=e2` calls the same `Chess::Rules.legal_moves`.
- After each move, status banner indicates: normal / check / mate / stalemate.
- Turbo Streams broadcast board + status + move list.

**Dependencies**: Epic G

---

### Epic I — Export + Snapshots (Optional)
**Description**: Support “save/serialize at any time”.

**Intended outcome**
- Minimum: `GET /games/:id/export` returns `{ fen: "...", pgn: optional }`.
- Optional: `POST /games/:id/snapshots` creates `GameSnapshot(game_id, fen, created_by_id, note)`.

**Dependencies**: Epic G

---

## 5) Risks & Open Questions

- Special rules (castling/en-passant/promotion) can be correctness traps; require fixture-driven tests.
- Concurrency: must avoid double-move commits; use optimistic locking or DB-level locks.
- Auth is required for “player owns side” enforcement.
- Naming collisions: avoid a Rails model named `Move` (conflicts with `Chess::Move`); prefer `MoveRecord`.

---

## 6) Recommendations for Next Steps

### Immediate Priority: UI Enhancements
1. **Check Indicator**
   - Add visual indicator (highlight, border, or overlay) on king square when in check
   - Update broadcast job to include check state in board render
   - Style should be attention-grabbing but not overwhelming

2. **Square Highlighting Improvements**
   - Replace solid color overlays with semi-transparent tints
   - Use `background-color` with opacity or CSS filters
   - Ensure light/dark square patterns remain visible through highlights
   - Test readability with pieces on highlighted squares

3. **Turn Indicator**
   - Display current player's turn prominently
   - Consider positioning: above board, below board, or integrated with player info
   - Update in real-time via Turbo Stream broadcasts
   - Include side-to-move from FEN parsing

4. **Theme System Architecture**
   - Convert `chess.css` to `chess.scss` for variable support
   - Define SCSS variable structure for:
     - Light/dark square colors
     - Highlight colors (selected, legal, check)
     - Border and shadow colors
     - UI chrome colors
   - Create theme files (e.g., `themes/_ayu-mirage.scss`, `themes/_standard.scss`)
   - Implement theme switching mechanism (data attribute or class on body)

### Technical Considerations
- Ensure SCSS compilation is properly configured in Rails asset pipeline
- Maintain backwards compatibility with existing board functionality
- Keep theme files modular for easy addition of new themes
- Consider accessibility (contrast ratios, colorblind-friendly options)
