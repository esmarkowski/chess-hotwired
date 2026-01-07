# Chess (Hotwire-native)

Multiplayer chess app built with Rails 8, Hotwire (Turbo + Stimulus), Slim, and importmap.

## Local development (native, no containers)

### Prereqs
- Ruby (see `.ruby-version`)
- Bundler
- SQLite (macOS ships with it)

### Setup
```sh
bundle install
bin/rails db:prepare
```

### Run
```sh
bin/rails s
```

### Test
```sh
bundle exec rspec
```

## Notes
- Development/test DB is SQLite (`config/database.yml`).
- Turbo Streams are used for realtime game updates.
- Chess rules live under `app/domains/chess`.
