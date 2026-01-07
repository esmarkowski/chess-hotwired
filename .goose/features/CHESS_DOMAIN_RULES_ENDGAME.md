# CHESS_DOMAIN_RULES_ENDGAME

## Summary
Derive game status and enforce endgame rules: check, mate, stalemate, and validation error reporting.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M3)
- Acceptance criteria:
  - `Chess::Rules.status(position)` returns: in_progress | check | checkmate | stalemate | draw (as implemented).
  - Illegal move submissions return deterministic, user-friendly reasons.
  - Minimum draw conditions: stalemate and optional 50-move rule (TBD).

## Tasks
- [ ] CHESS_301: Implement attack-map helpers and `in_check?(position, color)`
  - Owner: Back-end
  - Dependencies: [CHESS_202]
  - Status: todo
- [ ] CHESS_302: Implement status evaluation (check/checkmate/stalemate)
  - Owner: Back-end
  - Dependencies: [CHESS_203, CHESS_301]
  - Status: todo
- [ ] CHESS_303: Define domain error types (e.g., `IllegalMove`, `NotYourTurn`, `GameOver`)
  - Owner: Architect
  - Dependencies: [CHESS_201]
  - Status: todo
- [ ] CHESS_304: RSpec coverage for known mate/stalemate positions
  - Owner: QA
  - Dependencies: [CHESS_302]
  - Status: todo
- [ ] CHESS_305: Optional: add draw rules (50-move, threefold) + tests
  - Owner: Back-end
  - Dependencies: [CHESS_204]
  - Status: todo

## Risks / Questions
- User: Which draw rules are required for MVP (stalemate only vs full chess rules)?

## History
- 2026-01-07: Created by Project Manager subagent
