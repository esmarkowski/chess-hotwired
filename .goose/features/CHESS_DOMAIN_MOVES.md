# CHESS_DOMAIN_MOVES

## Summary
Implement legal move generation and move application, producing updated `Position` and FEN.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M2)
- Acceptance criteria:
  - `Chess::MoveGen.legal_moves(position)` returns only legal moves (king not left in check).
  - `Chess::Rules.apply_move(position, move)` returns a new position with correct ep/castling/halfmove/fullmove updates.
  - Covers: pawn moves (including promotion + en passant), castling, captures, basic legality.

## Tasks
- [x] CHESS_201: Define `Chess::Move` (from, to, promotion, castle flags) and notation helpers
  - Owner: Architect
  - Dependencies: [CHESS_103]
  - Status: done
- [x] CHESS_202: Implement pseudo-legal move generation per piece type
  - Owner: Back-end
  - Dependencies: [CHESS_201]
  - Status: done
- [ ] CHESS_203: Add king-safety filtering (in-check detection + legality filter)
  - Owner: Back-end
  - Dependencies: [CHESS_202]
  - Status: done
- [ ] CHESS_204: Implement move application (including castling rights, ep captures, promotion)
  - Owner: Back-end
  - Dependencies: [CHESS_201]
  - Status: in-progress
- [ ] CHESS_206: En-passant (generation + apply + legality)
  - Owner: Back-end
  - Dependencies: [CHESS_202, CHESS_203, CHESS_204]
  - Status: todo
  - Acceptance:
    - EP captures generated only when `en_passant` target exists and capture is legal.
    - Applying EP removes the captured pawn and clears EP target.
    - King-safety filter rejects EP if it exposes the king.
- [ ] CHESS_207: Castling (generation + apply + legality)
  - Owner: Back-end
  - Dependencies: [CHESS_202, CHESS_203, CHESS_204]
  - Status: todo
  - Acceptance:
    - Castling only when rights exist, path empty, and king does not castle out of/through/into check.
    - Applying castle moves both king and rook and clears castling rights.
- [ ] CHESS_208: Promotion UX support (domain stays strict)
  - Owner: Front-end
  - Dependencies: [CHESS_202, CHESS_204]
  - Status: todo
  - Acceptance:
    - UI submits promotion choice; server rejects missing/invalid promotion when required.
- [ ] CHESS_205: Add RSpec fixtures (common positions) and property-style tests (apply + undo optional)
  - Owner: QA
  - Dependencies: [CHESS_204]
  - Status: todo

## Risks / Questions
- Architect: Decide if the domain uses bitboards vs arrays (start simple unless perf issues appear).
- User: Confirm whether to support underpromotions (yes recommended).

## Notes
- Basic piece moves + king-safety filtering are implemented.
- Castling moves, en-passant captures, and full castling legality are still pending.

## History
- 2026-01-07: Created by Project Manager subagent
