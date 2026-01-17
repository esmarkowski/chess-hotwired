# Decision Log

This file records early architectural decisions so implementation stays aligned.

## 2026-01-07
- Rails: latest stable Rails 8
- Hotwire-native: Turbo + Stimulus are first-class
- JS: importmap (no jsbundling)
- Views: slim-rails (Slim templates)
- Canonical state: FEN stored on `games.fen`
- Auth: Rails built-in auth approach now; may migrate to Devise later
- Move transport: recommend UCI (`e2e4`, `e7e8q`)

## 2026-01-15
- Forking from moves: in multiplayer forks, the forking player keeps the same side as the source game (white stays white / black stays black).
