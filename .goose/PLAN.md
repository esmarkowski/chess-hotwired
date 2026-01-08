# Game Status Management & Current Pattern — PLAN

**Date:** January 8, 2026  
**Status:** Draft for Review

---

## 1) Problem Statement

The user requests two enhancements to the chess application:

1. **Game Status Management:** Add convenience methods to the Game model (`check?`, `checkmate?`, `stalemate?`, `in_play?`, `resigned?`) by converting the `status` field into a proper ActiveRecord enum with associated query methods.

2. **Current Pattern Implementation:** Implement Rails' Current pattern to provide `current_player` (a contextual `Player` decorator around `User` with game-specific methods like `white?`) and `current_game` helpers throughout controllers and views, following modern Rails conventions and the patterns described in model-agent.

---

## 2) Assumptions & Constraints

### Assumptions
- The Game model already has a `status` string field (currently storing values like "active", "check", "checkmate", "stalemate")
- The `Games::SubmitMove` service currently derives status values ("active", "check", "checkmate", "stalemate")
- There is no `resigned?` status currently being set (needs to be added)
- The application uses Hotwire (Turbo + Stimulus) with Slim templates
- Following Rails 8 conventions with rich domain models
- The Current pattern should be threadsafe and request-scoped as per Rails conventions
- Tests are using RSpec (based on `spec/` directory structure)

### Constraints
- Must maintain backward compatibility with existing `status` string values in the database
- Status changes should continue to work through `Games::SubmitMove` service
- Resignation logic needs controller endpoint and UI integration
- Current pattern should not add significant complexity to existing code

### Open Questions
- Should resignation be allowed at any time, or only when it's a player's turn?
- Should resigned games track which player resigned and when?
- Do we need a `Player` decorator class, or can we add methods directly to User in game context?
- Should `current_player` be nil when viewing a game you're not playing in?
- Is the Player concept worth the added complexity, or should we keep simpler helper methods?

---

## 3) High-Level Approach / Architecture Options

### Option A: Enum + Current Pattern with Player Decorator (Recommended)

**Game Status:**
- Convert `status` to ActiveRecord enum with values: `active`, `check`, `checkmate`, `stalemate`, `resigned`
- Auto-generates predicate methods: `game.active?`, `game.check?`, `game.checkmate?`, `game.stalemate?`, `game.resigned?`
- Add custom `in_play?` method (combines active? and check?)
- Add `resigned_by_user_id` column to track who resigned
- Update `Games::SubmitMove` to set enum values

**Current Pattern:**
- Create `app/models/current.rb` extending `ActiveSupport::CurrentAttributes`
- Add `attribute :user, :game, :player` to Current
- Create `app/models/player.rb` decorator wrapping User with game context
- Implement `Player#white?`, `Player#black?`, `Player#side`, `Player#turn?` methods
- Set Current attributes in `ApplicationController` via before_action
- Create `current_player`, `current_game` helper methods

**Pros:**
- Follows Rails conventions precisely (enum + Current pattern)
- Player decorator cleanly separates game-context behavior from User model
- Type-safe with proper enum scoping
- Highly testable with isolated Player decorator
- Matches model-agent patterns exactly

**Cons:**
- Additional Player class adds conceptual overhead
- Requires setting up Current in multiple controllers
- More code to maintain

### Option B: Enum + Simple Helpers (Simpler Alternative)

**Game Status:** Same as Option A

**Context Management:**
- Skip Player decorator entirely
- Add `current_game` helper in controllers/views
- Add game-context methods directly to User model or as helper methods
- Use instance variables `@current_game` instead of Current attributes

**Pros:**
- Simpler to understand and implement
- Less indirection, easier to debug
- No need for Current setup

**Cons:**
- Doesn't follow model-agent Current pattern recommendation
- Mixes game-context logic into User model or helpers
- Not threadsafe by design
- Less aligned with modern Rails practices

### Recommendation: Option A

While Option A requires more setup, it:
1. Follows modern Rails conventions with Current pattern
2. Aligns with model-agent skill guidance
3. Provides cleaner separation of concerns with Player decorator
4. Sets foundation for future game-context features (e.g., permissions, game-specific actions)
5. Is threadsafe and request-scoped by design

---

## 4) Major Workstreams / Epics

### Epic 1: Game Status Enum Implementation
**Description:** Convert the `status` field to an ActiveRecord enum and add convenience methods.

**Intended Outcome:**
- Game model has proper enum for status with predicate methods
- `game.active?`, `game.check?`, `game.checkmate?`, `game.stalemate?`, `game.resigned?` all work
- `game.in_play?` returns true for active or check states
- Tests cover all status states and transitions

**Dependencies:** None (foundational)

**Tasks (high-level):**
- Add enum definition to Game model
- Implement `in_play?` custom method
- Update existing tests to use enum methods instead of string comparisons
- Validate that `Games::SubmitMove` correctly sets enum values

### Epic 2: Resignation Feature
**Description:** Add ability for players to resign from a game with proper tracking.

**Intended Outcome:**
- Players can resign from games via controller action
- `resigned_by_user_id` tracks who resigned
- `resigned_at` timestamp captures when (via updated_at when status changes)
- UI includes resign button/link
- Turbo updates game view when resignation occurs

**Dependencies:** Epic 1 (needs enum in place)

**Tasks (high-level):**
- Add migration for `resigned_by_user_id` column
- Add `resign(user)` method to Game model
- Create `GamesController#resign` endpoint
- Add resign button to game view
- Update GamesController to handle resign action
- Add tests for resignation logic

### Epic 3: Current Pattern Foundation
**Description:** Implement Rails Current pattern with user and game context.

**Intended Outcome:**
- `Current.user` available throughout request lifecycle
- `Current.game` available in game-related controllers
- Threadsafe, request-scoped attributes
- Controllers set Current attributes in before_actions
- Tests can set Current attributes for isolated testing

**Dependencies:** None (can be done in parallel with Epic 1)

**Tasks (high-level):**
- Create `app/models/current.rb` with user and game attributes
- Update ApplicationController to set `Current.user` from session
- Update GamesController to set `Current.game` from params
- Update MovesController to set `Current.game` from params
- Add tests demonstrating Current usage

### Epic 4: Player Decorator Implementation
**Description:** Create Player decorator to encapsulate user behavior in game context.

**Intended Outcome:**
- `Player` class wraps User with game reference
- `player.white?` and `player.black?` work correctly
- `player.side` returns `:white`, `:black`, or `nil`
- `player.turn?` checks if it's player's turn based on FEN
- `player.can_move?` combines player and turn checks
- Current.player returns Player instance when in game context

**Dependencies:** Epic 3 (needs Current pattern)

**Tasks (high-level):**
- Create `app/models/player.rb` decorator
- Implement `white?`, `black?`, `side`, `turn?`, `can_move?` methods
- Add Player to Current attributes
- Create helper method `current_player` that returns `Current.player`
- Refactor existing `side_for(user)` logic to use Player
- Add comprehensive Player tests

### Epic 5: Controller & View Refactoring
**Description:** Update controllers and views to use Current pattern and new enum methods.

**Intended Outcome:**
- Controllers use `current_game` and `current_player` instead of instance variables
- Views access `current_player.white?` and `current_game.in_play?`
- Status checks use enum predicates (`game.checkmate?`) instead of string comparisons
- Code is cleaner and more Rails-idiomatic

**Dependencies:** Epic 1, 3, 4 (needs enum, Current, and Player)

**Tasks (high-level):**
- Update GamesController to use `current_game`
- Update MovesController to use `current_player` and `current_game`
- Refactor game views to use enum methods and current helpers
- Update JavaScript/Stimulus controllers if needed
- Ensure all game-related authorization uses current_player
- Update/add tests for refactored code

---

## 5) Risks & Open Questions

### Risks

**Risk 1: Breaking Existing Functionality**
- Changing from string comparisons to enum methods could break existing code
- **Mitigation:** Comprehensive test coverage before and after, careful grep for all status references

**Risk 2: Current Pattern Complexity**
- Introducing Current + Player might be over-engineering for current needs
- **Mitigation:** Implement incrementally, Epic 3 before 4 allows pause for feedback

**Risk 3: Turbo Stream Updates**
- Status changes need to trigger proper Turbo updates for real-time gameplay
- **Mitigation:** Ensure MoveRecord callbacks continue to work, test real-time updates

**Risk 4: Multi-player Context**
- Solo games (same user is both white and black) need special handling in Player
- **Mitigation:** Test solo game scenarios explicitly, handle in Player#side logic

### Open Questions

1. **Resignation Restrictions:** Can players resign at any time, or only on their turn?
   - **Recommendation:** Allow resignation at any time (chess convention)

2. **Resignation Tracking:** Should we create a `Resignation` state record (like Closure in model-agent examples) instead of just a status?
   - **Recommendation:** Start simple with `resigned_by_user_id` column, can refactor to state record later if needed

3. **Player Complexity:** Is Player decorator worth it, or should we keep simpler helper methods?
   - **Recommendation:** Yes, worth it for clean separation and future extensibility

4. **View Access:** Should views have direct access to `current_player` and `current_game`, or should we pass explicitly?
   - **Recommendation:** Make available as helpers for convenience, matching Rails conventions

5. **Other Status Values:** Are there other game states we should support? (draw offer, timeout, abandoned)
   - **Recommendation:** Start with requested states, add others as needed

---

## 6) Recommendations for Next Steps

### For the Project Manager:

1. **Review and Approve Plan:** Ensure this plan aligns with user intent and project direction

2. **Break Down into Features:**
   - Each epic above could become a feature file in `.goose/features/`
   - Epic 5 (refactoring) could be merged with earlier epics

3. **Coordinate Specialized Agents:**
   - **@model-agent:** Game enum, Player decorator, Current model
   - **@migration-agent:** Add `resigned_by_user_id` column
   - **@crud-agent:** Add resign controller action
   - **@turbo-agent:** Ensure real-time updates for status changes
   - **@test-agent:** Comprehensive test coverage throughout

4. **Sequence Implementation:**
   ```
   Phase 1: Foundations
   - Epic 1 (Game Status Enum)
   - Epic 3 (Current Pattern)
   
   Phase 2: Features
   - Epic 2 (Resignation) - can start after Epic 1
   - Epic 4 (Player Decorator) - needs Epic 3
   
   Phase 3: Integration
   - Epic 5 (Refactoring) - needs all previous epics
   ```

5. **Consider Iteration Points:**
   - After Epic 1: Validate enum approach with user
   - After Epic 3: Validate Current pattern approach before Player decorator
   - After Epic 4: Get user feedback on Player API before widespread refactoring

### For the User:

1. **Clarify Open Questions:**
   - Confirm resignation rules (anytime vs. only on turn)
   - Approve Player decorator approach vs. simpler helpers
   - Identify any other game states to support

2. **Review Priority:**
   - Are status enums and basic convenience methods sufficient initially?
   - Is Current pattern + Player decorator required now, or can it be deferred?
   - Should resignation feature be MVP or include additional UI/UX?

3. **Provide Examples:**
   - Share any specific controller or view code where you envision using `current_player.white?`
   - Clarify what other "game context" behavior Player should provide beyond color checking

---

## Appendix: Key Technical Details

### Game Enum Definition
```ruby
# app/models/game.rb
class Game < ApplicationRecord
  enum :status, {
    active: "active",
    check: "check",
    checkmate: "checkmate",
    stalemate: "stalemate",
    resigned: "resigned"
  }, default: :active

  def in_play?
    active? || check?
  end
  
  def over?
    checkmate? || stalemate? || resigned?
  end
end
```

### Current Pattern Structure
```ruby
# app/models/current.rb
class Current < ActiveSupport::CurrentAttributes
  attribute :user, :game, :player
  
  def player
    @player ||= Player.new(user: user, game: game) if user && game
  end
end

# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :set_current_user
  
  private
  
  def set_current_user
    Current.user = current_user
  end
end
```

### Player Decorator
```ruby
# app/models/player.rb
class Player
  attr_reader :user, :game
  
  def initialize(user:, game:)
    @user = user
    @game = game
  end
  
  def white?
    game.white_user_id == user.id
  end
  
  def black?
    game.black_user_id == user.id
  end
  
  def side
    return :white if white?
    return :black if black?
    nil
  end
  
  def turn?
    return false unless side
    position = Chess::Position.from_fen(game.fen)
    position.side_to_move == side
  end
  
  def can_move?
    side.present? && turn?
  end
end
```

---

**End of Plan**


---
---

# ARCHIVED: Previous Plan (Multiplayer Chess)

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
