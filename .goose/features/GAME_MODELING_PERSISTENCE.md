# GAME_MODELING_PERSISTENCE

## Summary
Persist multiplayer games and moves with a rebuildable, auditable history (FEN snapshots + move list).

## Context
- Source plan: `.goose/PLAN.md` (Milestone M4)
- Acceptance criteria:
  - A `Game` can be created/joined by two players (guest tokens acceptable).
  - Moves are persisted with ordering and author.
  - Game state can be rebuilt deterministically from initial FEN + moves OR by stored current FEN.

## Tasks
- [x] GAME_401: Define data model (Game, Player/Participant, Move) and migrations
  - Owner: Architect
  - Dependencies: [SETUP_001, AUTH_001]
  - Status: done
  - Notes: Decide on guest identity strategy (signed cookie vs join tokens).
- [x] GAME_402: Implement `Games::Create` and `Games::Join` services
  - Owner: Back-end
  - Dependencies: [GAME_401]
  - Status: done
  - Notes: Implemented directly in `GamesController` for now; extract services later if desired.
- [x] GAME_403: Implement `Games::LoadState` (hydrate `Chess::Position` from persisted state)
  - Owner: Back-end
  - Dependencies: [CHESS_102, GAME_401]
  - Status: done
  - Notes: Implemented via `GamesController#show` hydrating `Chess::Position` from `games.fen`.
- [x] GAME_404: Implement `Games::SubmitMove` transaction (validate, apply, persist, update status)
  - Owner: Back-end
  - Dependencies: [CHESS_204, CHESS_302, GAME_403]
  - Status: done
- [ ] GAME_405: RSpec model/service coverage (concurrency + turn order)
  - Owner: QA
  - Dependencies: [GAME_404]
  - Status: todo

## Risks / Questions
- Architect: Decide whether to store only moves (event-sourcing) vs also store current FEN for quick loads.
- User: Should spectators be supported (read-only subscriptions)?

## History
- 2026-01-07: Created by Project Manager subagent
