# CHESS_DOMAIN_FEN_POSITION

## Summary
Implement the core chess domain primitives: FEN parsing/serialization and an immutable-ish `Position` representation.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M1)
- Acceptance criteria:
  - `Chess::FEN.parse(fen).to_fen == fen` for canonical inputs.
  - `Chess::Position` exposes: piece placement, side to move, castling rights, en-passant square, halfmove clock, fullmove number.
  - All code lives under `app/domains/chess/**` and is covered by RSpec.

## Tasks
- [x] CHESS_101: Define domain namespace and core value objects (Square, Piece, Color)
  - Owner: Architect
  - Dependencies: [SETUP_003]
  - Status: done
- [x] CHESS_102: Implement FEN parser + serializer (including validation errors)
  - Owner: Back-end
  - Dependencies: [CHESS_101]
  - Status: done
- [x] CHESS_103: Implement `Chess::Position` with helpers (piece_at, occupied?, king_square)
  - Owner: Back-end
  - Dependencies: [CHESS_102]
  - Status: done
- [x] CHESS_104: RSpec unit tests for FEN edge cases (castling, ep-square, empty ranks)
  - Owner: QA
  - Dependencies: [CHESS_102]
  - Status: done

## Risks / Questions
- Architect: Confirm canonicalization rules (e.g., normalize ep-square when not capturable?).

## Notes
- `Chess::FEN` is an acronym constant; Zeitwerk is configured to inflect `fen.rb` -> `FEN`.

## History
- 2026-01-07: Created by Project Manager subagent
