# EXPORT_SNAPSHOTS_REPLAY

## Summary
Add export and snapshot tooling: FEN snapshots over time, move list export, and basic replay.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M7)
- Acceptance criteria:
  - A game can be exported as JSON including initial FEN, moves, and final status.
  - The server can return a FEN snapshot for any move number.
  - A simple replay page can step through moves (MVP: server-rendered).

## Tasks
- [ ] EXP_701: Define export schema (JSON; PGN optional later)
  - Owner: Architect
  - Dependencies: [GAME_401]
  - Status: todo
- [ ] EXP_702: Implement snapshot computation (`fen_at(move_number)`) using domain apply
  - Owner: Back-end
  - Dependencies: [CHESS_204, GAME_403]
  - Status: todo
- [ ] EXP_703: Add export endpoint(s) and controller/actions
  - Owner: Back-end
  - Dependencies: [EXP_701, EXP_702]
  - Status: todo
- [ ] EXP_704: Build replay UI (step forward/back; show move list)
  - Owner: Front-end
  - Dependencies: [EXP_703]
  - Status: todo
- [ ] EXP_705: RSpec coverage for export + snapshot correctness
  - Owner: QA
  - Dependencies: [EXP_703]
  - Status: todo

## Risks / Questions
- User: Do you need PGN export for MVP, or is JSON sufficient?

## History
- 2026-01-07: Created by Project Manager subagent
