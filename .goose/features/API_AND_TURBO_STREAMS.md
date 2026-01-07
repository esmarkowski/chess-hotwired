# API_AND_TURBO_STREAMS

## Summary
Expose endpoints for move submission and legal move queries, and broadcast Turbo Stream updates so all clients stay in sync.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M5)
- Acceptance criteria:
  - `POST /games/:id/moves` validates server-side and returns updated state (FEN + status) or errors.
  - `GET /games/:id/legal_moves` returns legal moves for a square or full list (TBD) based on current server state.
  - Turbo Streams broadcast board + status updates on successful moves.

## Tasks
- [ ] API_501: Define routes + controllers for games and moves
  - Owner: Back-end
  - Dependencies: [GAME_404, AUTH_003]
  - Status: done
- [ ] API_502: Implement legal-moves endpoint using domain move gen
  - Owner: Back-end
  - Dependencies: [CHESS_203, GAME_403]
  - Status: done
- [ ] API_503: Implement move submission endpoint (calls `Games::SubmitMove`)
  - Owner: Back-end
  - Dependencies: [API_501, GAME_404, AUTH_003]
  - Status: done
- [ ] API_504: Turbo Stream broadcasting (board partial, move list, status banner)
  - Owner: Back-end
  - Dependencies: [API_503]
  - Status: done
  - Notes: Works via controller broadcast calls; consider `after_commit` hardening.
- [ ] API_505: Request specs for endpoints + Turbo broadcasts
  - Owner: QA
  - Dependencies: [API_504]
  - Status: in-progress

## Risks / Questions
- Architect: Decide payload format for moves (UCI-like `e2e4` vs JSON `{from,to,promotion}`) and canonical response schema.

## History
- 2026-01-07: Created by Project Manager subagent
