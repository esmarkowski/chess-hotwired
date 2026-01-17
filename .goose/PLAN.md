
---
# Plan: Fork Game from Moves

**Created:** January 15, 2026  
**Goal:** Let players fork a new game from any historical move state, with a confirm step and a multiplayer “opponent must accept” modal flow.

**Note:** The previously active UI-preferences plan has been archived to `.goose/PLAN-archived-20260115-ui-preferences.md`.

## 1. Problem Statement

Users should be able to hover over the moves list and fork a new game based on the board position at that move.

UX requirements:

- On hover of a move row, show a fork icon (`fa-duotone fa-solid fa-split`) just left of the move’s elapsed time.
- Clicking the icon asks the user to confirm they want to fork.
- In multiplayer games, forking should create a “fork request” to the opponent.
  - The opponent sees a modal (styled like the existing Join Game modal) to accept/decline.
  - On accept, a new game is created from that historical position and both players are automatically navigated to it.

Core product intent:

- Make it fast to explore “what if” lines from any point.
- Preserve multiplayer consent (no surprising forced games).

## 2. Assumptions & Constraints

Assumptions:

- The app already stores historical position snapshots per move (e.g., a FEN-after-move on each move record).
- Both players are logged in (the game pages require login).
- Turbo Streams is available for real-time UI updates, and modals are implemented using Slim + Stimulus.

Constraints:

- Must not alter the original game state.
- Must be safe under concurrent clicks (idempotency / double-submit).
- Keep UX consistent with existing modals and Hotwire conventions.

Open questions (need confirmation, but can be implemented with sane defaults):

- “Board at that point in time”: should fork use the position *after* the chosen move, or *before* it?
  - Default recommendation: use “after” (the visible state implied by the move row).
- What sides should players be in the forked game?
  - Confirmed requirement: the forking player keeps the same side they had in the source game (white stays white / black stays black).
  - Default recommendation: preserve the original white/black assignments for both players when the opponent accepts.
- Should spectators be allowed to fork?
  - Default recommendation: allow any logged-in viewer to fork into a *solo* game, but require player/opponent consent for multiplayer.

## 3. High-Level Approach / Architecture Options

### Option A: Turbo Stream + per-user notifications (Recommended)

Approach:

- Introduce a small “fork request” record representing: requester, opponent, source game, source move (or FEN snapshot), status.
- Add a per-user Turbo Stream subscription (e.g., `turbo_stream_from current_user`) so the server can target the opponent only.
- When a fork request is created, broadcast a Turbo Stream that renders a modal partial into a known modal outlet on the opponent’s page.

Pros:

- Clean targeting (only opponent sees the accept modal).
- Uses the same Turbo primitives already used for board + moves updates.
- Server-driven UI: easy to keep in sync.

Cons:

- Requires adding a “modal outlet” and per-user stream subscription.

### Option B: Broadcast on the game stream and filter client-side

Approach:

- Broadcast the fork request to `turbo_stream_from current_game`.
- Client-side Stimulus decides whether to show the modal based on user id.

Pros:

- Less wiring (no per-user stream).

Cons:

- Leaks intent to both clients; harder to reason about privacy/UX.
- More JS conditionals.

### Option C: Dedicated ActionCable channel for fork invitations

Approach:

- Add a channel that streams to a user (or game) and emits JSON events.
- Stimulus listens for events and opens modals.

Pros:

- Very flexible.

Cons:

- Duplicates capabilities Turbo already provides.
- More custom client code to maintain.

Recommendation: Option A.

## 4. Major Workstreams / Epics

### Epic 1: Move-list UI affordance

Outcome: fork icon appears on move hover and triggers the flow.

- Add hover styling and button placement “just left of move time” in the move row layout.
- Ensure clicking the fork icon does not interfere with existing hover highlight behavior.
- Include the necessary identifiers in the DOM (move id/ply and/or FEN snapshot reference).

### Epic 2: Fork request lifecycle (server-side)

Outcome: a persisted, auditable fork request with a clean state machine.

- Define a small record to store:
  - source game
  - source move reference (ply/move record) and/or stored FEN
  - requester user + opponent user
  - status: pending/accepted/declined/expired
  - forked game (once created)
- Add endpoints:
  - create fork request
  - accept/decline fork request
- Authorization:
  - Only a player (or allowed viewer) can create.
  - Only the targeted opponent can accept/decline.

### Epic 3: Fork game creation

Outcome: new game is created from a historical position deterministically.

- Implement a service that:
  - Validates the selected snapshot is part of the source game.
  - Creates the new game with `fen` set to the snapshot.
  - Sets players and mode:
    - Multiplayer: preserve original players/sides, ensuring the requester keeps their side.
    - Solo fallback: requester keeps their side where possible (or default to white if not applicable).
  - Ensures the forked game starts in a sane status (active/check based on FEN if needed).
- Decide what the move history should be:
  - Default: new game starts “fresh” at that position (no inherited move records).
  - Optionally: store a reference back to the source for UI context.

### Epic 4: Opponent accept modal + navigation

Outcome: opponent sees a modal similar to Join Game; accept creates game and redirects both.

- Create modal partial(s):
  - opponent view: Accept / Decline
  - requester view: “Request sent / waiting” (optional but recommended)
- On accept:
  - Server creates forked game and updates fork request.
  - Notify both parties to navigate to the new game.
    - Prefer Turbo-driven navigation (Turbo.visit) triggered by a Turbo Stream payload.

### Epic 5: Reliability, idempotency, and UX polish

Outcome: no double-forks, predictable errors, and good user feedback.

- Prevent duplicate requests for the same (game, move, requester, opponent) while pending.
- Add expiration semantics (e.g., auto-expire after N minutes) or manual cancel.
- Handle edge cases:
  - opponent offline
  - opponent not yet joined the original game
  - solo mode

### Epic 6: Testing (RSpec)

Outcome: confidence primarily via request specs (system specs optional).

- Request specs:
  - create fork request (authorized) → pending
  - accept request (opponent only) → creates new game with expected FEN and assigns players
  - decline request → status changes and no game created
- Optional system specs (Capybara):
  - minimal smoke for hover/icon visibility and accept navigation

## 5. Risks & Open Questions

- “Navigate both clients” is the trickiest UX detail; Turbo Streams can render UI, but navigation may require a small Stimulus helper.
- If multiple game tabs are open, ensure requests target the right tab and don’t show duplicate modals.
- Determine canonical “snapshot at move”: use stored FEN-after-move vs recompute; prefer stored snapshot for correctness/performance.

## 6. Recommendations for Next Steps

### Agent Plan (how to execute using available agents)

1. **implement-agent**
   - Orchestrate the full feature end-to-end, keeping changes minimal and conventional.
2. **backend-developer**
   - Implement fork request lifecycle endpoints and the “fork game from snapshot” service.
3. **turbo_agent**
   - Implement Turbo Stream targeting, modal rendering, and “navigate both clients” behavior.
4. **frontend-developer**
   - Implement hover icon placement, confirm flow, and modal UX consistent with Join Game.
5. **review-agent**
   - Review security/authorization and ensure Hotwire conventions are followed.
6. **qa**
   - Add/verify RSpec request + system coverage; validate key edge cases.

### Acceptance Criteria

- Hovering a move row reveals the split/fork icon just left of the move time.
- Clicking the icon prompts for confirmation.
- In multiplayer:
  - Opponent receives an accept/decline modal.
  - Accept creates a new game from the chosen snapshot and navigates both players to it.
  - The forking player’s side is preserved in the forked game.
  - Decline leaves current game unchanged and provides clear feedback.
- In solo (or if no opponent exists): forking immediately creates a new solo game from the snapshot.
