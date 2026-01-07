# UI_BOARD_HERO_MENU

## Summary
Make the game page board-first: the board should dominate the viewport, with secondary actions hidden behind a compact options menu.

## Acceptance Criteria
- Board is visually dominant (fills most available viewport height/width), centered.
- Status block is not shown on the game page.
- Moves are hidden by default.
- A single options icon menu provides:
  - Copy link
  - Copy FEN
  - Toggle moves panel

## UX Notes
- Keep interactions keyboard/mouse friendly.
- Menu should close on outside click and Escape.
- Moves panel can still receive Turbo updates while hidden.

## Risks
- Turbo Streams that target removed DOM nodes should be updated to avoid noisy no-op updates.

## History
- 2026-01-07: Created for current UX iteration
- 2026-01-07: Implemented (board-first layout, options menu, moves toggle) and verified via RSpec
