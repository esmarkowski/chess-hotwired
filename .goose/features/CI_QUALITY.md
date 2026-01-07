# CI_QUALITY

## Summary
Set up CI and quality gates (RSpec + linting optional) to keep the new codebase reliable as chess logic grows.

## Context
- Source plan: `.goose/PLAN.md` (Milestone M0)
- Acceptance criteria:
  - GitHub Actions runs on PRs.
  - CI executes `bundle exec rspec` and fails on test failures.
  - Coverage includes domain tests for chess rules.

## Tasks
- [x] CI_001: Add GitHub Actions workflow for Ruby + Postgres service
  - Owner: Back-end
  - Dependencies: [SETUP_001]
  - Status: done
  - Notes: Use SQLite in CI (no DB service) unless we later switch to Postgres.
- [x] CI_002: Add RSpec config and a smoke spec (boot + basic request)
  - Owner: QA
  - Dependencies: [SETUP_002]
  - Status: done
- [ ] CI_003: Add RuboCop (optional) and run as separate CI job
  - Owner: Back-end
  - Dependencies: [SETUP_002]
  - Status: done
  - Notes: Optional early on; can be deferred until after M2.
- [ ] CI_004: Add simple performance guardrails for move generation tests (time bounds)
  - Owner: QA
  - Dependencies: [CHESS_201]
  - Status: todo

## Risks / Questions
- User: Do you want coverage reporting (SimpleCov) as a gate?

## History
- 2026-01-07: Created by Project Manager subagent
