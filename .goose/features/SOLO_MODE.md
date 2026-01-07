# SOLO_MODE

## Summary
Allow a single authenticated user to play both sides in the same game.

## Context
- Motivation: Improve play/testing experience without requiring a second player.
- Non-goals: AI opponent, analysis engine, or puzzle mode.

## Acceptance Criteria
- A user can create a game in “solo” mode.
- The same user is authorized to submit moves for both colors.
- Turn enforcement still applies (side-to-move must match the move).
- Spectators cannot submit moves.

## Notes
- This feature should not weaken server-truth legality checks.
- UI should clearly keep the board as primary; solo vs multiplayer can remain a creation-time setting.

## History
- 2026-01-07: Documented after implementation
