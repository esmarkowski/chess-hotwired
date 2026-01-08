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

## CI/CD Configuration

### GitHub Actions
The repository uses GitHub Actions for continuous integration with four jobs:
- `scan_ruby` - Brakeman security scanning and bundler-audit
- `scan_js` - JavaScript dependency security audit
- `lint` - RuboCop style checking with caching
- `test` - RSpec test suite with asset precompilation

### Credentials Setup
The application uses Rails encrypted credentials (`config/credentials.yml.enc`).

**For local development:**
- Rails uses `config/master.key` (git-ignored)
- Generate with: `EDITOR=nano bin/rails credentials:edit`

**For GitHub Actions:**
- Set `RAILS_MASTER_KEY` as a repository secret
- Required for tests that access `Rails.application.credentials`
- Navigate to: Settings → Secrets and variables → Actions → Repository secrets

**Note:** This app uses a single master key for all environments. Per-environment credentials (e.g., `config/credentials/production.yml.enc`) can be added if you need environment-specific secrets.

## Notes
- Development/test DB is SQLite (`config/database.yml`).
- Turbo Streams are used for realtime game updates.
- Chess rules live under `app/domains/chess`.
