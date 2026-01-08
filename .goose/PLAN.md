# GitHub Actions CI/CD Fix Plan

**Date:** January 8, 2026  
**Status:** In Planning

---

## 1) Problem Statement

The repository has multiple failing GitHub Actions workflows preventing successful CI/CD:

1. **Brakeman Slim parsing error**: The scan_ruby job fails because Brakeman's Slim parser encounters a syntax error at line 5, column 27 of `app/views/games/_status.html.slim`. The issue is with the parenthesized interpolation `(#{game.result})`.

2. **Propshaft asset compilation in tests**: The test job fails because Tailwind CSS assets aren't being compiled before tests run. Tests expect `tailwind.css` to exist in the asset load path, but it's missing in the CI environment.

3. **Outdated GitHub Actions dependencies**: Three Dependabot PRs need to be merged:
   - `importmap-rails` 2.2.2 → 2.2.3
   - `actions/cache` v4 → v5
   - `actions/checkout` v5 → v6

4. **Credentials configuration uncertainty**: The repository has `RAILS_MASTER_KEY` configured as a repository secret, but there's uncertainty about whether per-environment secrets are needed.

---

## 2) Assumptions & Constraints

### Assumptions
- The repository uses Rails 8.1.1 with Propshaft (not Sprockets)
- Asset compilation is handled by `tailwindcss-rails` and `dartsass-rails` gems
- Tests are run with RSpec
- Brakeman 7.1.2 uses the Prism parser and has strict Slim parsing requirements
- The workflow needs to work in the CI environment where no local asset compilation has occurred
- Credentials are managed with `config/credentials.yml.enc` and a single master key

### Constraints
- Cannot break existing tests
- Must maintain backward compatibility
- Changes should work in both local and CI environments
- Asset precompilation must be fast enough for CI

### Open Questions
1. Does the test suite actually require access to encrypted credentials, or can we remove `RAILS_MASTER_KEY` from the test job?
2. Are there other Slim templates with similar syntax patterns that will fail Brakeman?
3. Should we add a dedicated Slim linting step, or rely on Brakeman?

---

## 3) High-Level Approach

**Philosophy**: Fix root causes rather than workarounds
- Address the Slim syntax issue directly (proper Slim attribute syntax)
- Compile assets in CI environment to match production behavior
- Update dependencies via Dependabot PRs
- Validate credentials configuration is appropriate

### Option A: Fix Slim Syntax + Precompile Assets in CI (Recommended)

**Pros:**
- Addresses root causes directly
- Matches production asset pipeline behavior
- No workarounds or hacks
- Consistent with Rails 8 best practices
- Tests run with properly compiled assets just like production

**Cons:**
- Requires CI workflow changes for asset precompilation
- Slightly longer CI run time (minimal, ~10 seconds)

### Option B: Disable Brakeman Slim Checking + Use Test Assets

**Pros:**
- Quick fix
- Minimal changes

**Cons:**
- Loses security scanning for Slim templates
- Doesn't reflect real-world asset handling
- Technical debt accumulates
- Doesn't actually solve the problems

**Recommendation:** Option A is strongly preferred. The Slim syntax issue is legitimate (Brakeman rightfully expects proper attribute syntax), and tests should run with properly compiled assets just like production.

---

## 4) Major Workstreams / Epics

### Epic 1: Fix Slim Template Syntax Error
**Goal**: Resolve the Brakeman parsing error in `_status.html.slim`

**Current Problem:**
- Line 5: `.text-sm.text-slate-600 (#{game.result})`
- Brakeman's Slim parser expects proper attribute syntax
- The parenthesized interpolation `(#{game.result})` looks like malformed attribute syntax

**Solution Options:**
1. Use pipe `|` for plain text: `.text-sm.text-slate-600 | (#{game.result})`
2. Use inline Ruby: `.text-sm.text-slate-600 = "(#{game.result})"`
3. Use text interpolation: `.text-sm.text-slate-600 #{game.result}` (without parentheses)
4. Use span wrapper: `.text-sm.text-slate-600: span (#{game.result})`

**Recommended:** Option 1 (pipe syntax) - most explicit and Slim-idiomatic

**Intended Outcome:**
- Brakeman successfully parses all Slim templates without errors
- The game result displays correctly with proper spacing and parentheses
- scan_ruby job passes in GitHub Actions

**Dependencies:** None

**Estimated Effort:** 5 minutes  
**Status:** ⏳ PENDING

---

### Epic 2: Configure Asset Precompilation for CI Test Environment
**Goal**: Ensure Tailwind CSS and other assets are compiled before running tests in GitHub Actions

**Current Problem:**
```
Propshaft::MissingAssetError:
  The asset 'tailwind.css' was not found in the load path.
```

**Root Cause:**
- In local development, `Procfile.dev` runs `bin/rails tailwindcss:watch` and `bin/rails dartsass:watch`
- These watchers compile CSS files to `app/assets/builds/`
- Propshaft serves these compiled files
- In CI, no watchers run, so assets aren't compiled before tests

**Solution:**
Add asset precompilation step to `.github/workflows/ci.yml` test job:

```yaml
- name: Precompile assets
  env:
    RAILS_ENV: test
  run: |
    bin/rails tailwindcss:build
    bin/rails dartsass:build

- name: Run tests
  env:
    RAILS_ENV: test
    RAILS_MASTER_KEY: ${{ secrets.RAILS_MASTER_KEY }}
  run: |
    bin/rails db:prepare
    bundle exec rspec
```

**Alternative Approach:**
Use unified precompile command if available:
```yaml
- name: Precompile assets
  env:
    RAILS_ENV: test
  run: bin/rails assets:precompile
```

**Intended Outcome:**
- Tests run successfully in CI with all required assets available
- No `Propshaft::MissingAssetError` for `tailwind.css`
- test job passes in GitHub Actions
- Asset compilation time adds <30 seconds to CI run

**Dependencies:** None

**Estimated Effort:** 15 minutes  
**Status:** ⏳ PENDING

---

### Epic 3: Update GitHub Actions Workflow Versions
**Goal**: Merge Dependabot PRs and update action versions in the workflow file

**Current State:**
- Using `actions/checkout@v5` - v6 available
- Using `actions/cache@v4` - v5 available
- Using `importmap-rails` 2.2.2 - 2.2.3 available

**Changes Required:**

1. **Update workflow file** (`.github/workflows/ci.yml`):
```yaml
# In all jobs (scan_ruby, scan_js, lint, test)
- name: Checkout code
  uses: actions/checkout@v6  # was v5

# In lint job only
- name: Prepare RuboCop cache
  uses: actions/cache@v5  # was v4
```

2. **Merge Dependabot PRs:**
- Merge PR #3: Bump importmap-rails from 2.2.2 to 2.2.3
- Merge PR for actions/cache bump (if exists)
- Merge PR for actions/checkout bump (if exists)

**Note:** Typically action version updates are handled by updating the workflow YAML directly rather than merging separate PRs. The gem update (importmap-rails) should be merged via the Dependabot PR.

**Intended Outcome:**
- All GitHub Actions use the latest stable versions
- Security patches and improvements from newer action versions are applied
- Gemfile.lock updated with importmap-rails 2.2.3
- All jobs continue to run without breaking changes

**Dependencies:** None (can be done independently)

**Estimated Effort:** 10 minutes  
**Status:** ⏳ PENDING

---

### Epic 4: Validate and Document Credentials Configuration
**Goal**: Document and validate the Rails credentials setup for CI/CD

**Current Setup:**
- Repository has `RAILS_MASTER_KEY` configured as a repository secret
- Used in test job environment variables
- Question: Is this needed? Should we use per-environment credentials?

**Analysis:**

**When RAILS_MASTER_KEY is needed in tests:**
- If tests access `Rails.application.credentials` to read secrets
- If initializers loaded during tests decrypt credentials
- If eager loading (`config.eager_load = ENV["CI"].present?`) triggers credential access

**When NOT needed:**
- If tests use fixtures/test data only
- If no code paths access encrypted credentials during test runs
- If test environment doesn't require third-party API keys

**Default Rails 8 Behavior:**
- Single `config/credentials.yml.enc` with one `config/master.key`
- Per-environment credentials are optional (e.g., `config/credentials/test.yml.enc`)

**Recommendation:**
1. **Keep current setup** - Single `RAILS_MASTER_KEY` repository secret is standard and correct
2. **Only add per-environment credentials if you explicitly create them** (e.g., `config/credentials/test.yml.enc`)
3. **Test if secret is actually needed:**
   - Try removing `RAILS_MASTER_KEY` from test job
   - If tests pass, it's not needed (can remove for security)
   - If tests fail with credentials error, it's required (keep it)

**Intended Outcome:**
- Clear understanding of when `RAILS_MASTER_KEY` is needed
- Confirmation that current setup is appropriate
- Documentation in README or repository settings notes

**Implementation:**
1. Create documentation note in README.md or docs/
2. Consider testing without the secret to see if it's truly needed
3. If not needed, remove from workflow for defense in depth

**Dependencies:** None

**Estimated Effort:** 15 minutes  
**Status:** ⏳ PENDING

---

## 5) Risks & Open Questions

### Risks

**Risk 1: Asset Precompilation Time**
- **Likelihood**: Low
- **Impact**: Low (adds ~10-30 seconds to CI run)
- **Mitigation**: Use caching for node_modules if needed, optimize asset builds

**Risk 2: Missing Asset Dependencies**
- **Likelihood**: Low (current gems should handle it)
- **Impact**: Medium (tests would fail)
- **Mitigation**: Verify tailwindcss-rails and dartsass-rails work in CI environment

**Risk 3: Slim Syntax Change Visual Impact**
- **Likelihood**: Very Low
- **Impact**: Very Low (just formatting)
- **Mitigation**: Manual test in browser after fix, verify parentheses display correctly

**Risk 4: Breaking Existing Workflows**
- **Likelihood**: Very Low (action updates are backward compatible)
- **Impact**: High (CI would stop working)
- **Mitigation**: Test in feature branch first, check action changelogs

### Open Questions

1. **Q: Does the test suite actually require access to encrypted credentials?**
   - **Research**: Try removing `RAILS_MASTER_KEY` from test job and see if tests pass
   - **Decision Point**: If not needed, remove for security; if needed, document why

2. **Q: Are there other Slim templates with similar syntax issues?**
   - **Research**: Run `brakeman` locally after fix to check for other errors
   - **Decision Point**: Consider adding slim_lint if multiple issues found

3. **Q: Should we cache compiled assets in CI?**
   - **Research**: Measure asset compilation time, assess if caching worth complexity
   - **Decision Point**: If <30 seconds, skip caching; if >1 minute, add cache step

4. **Q: Do action version updates have breaking changes?**
   - **Research**: Check GitHub Actions changelogs for v5→v6 (checkout) and v4→v5 (cache)
   - **Decision Point**: Review before updating, adjust workflow if needed

---

## 6) Recommendations for Next Steps

### For Implement Agent

**Implementation Sequence:**

**Phase 1: Critical Path (Fixes CI Failures)**
1. **Epic 1**: Fix Slim syntax (5 minutes)
   - Edit `app/views/games/_status.html.slim` line 5
   - Use pipe syntax: `.text-sm.text-slate-600 | (#{game.result})`
   - Run `bin/brakeman --no-pager` locally to verify
   - Commit and push to feature branch

2. **Epic 2**: Add asset precompilation to CI (15 minutes)
   - Edit `.github/workflows/ci.yml`
   - Add precompilation step before tests
   - Test locally with `RAILS_ENV=test bin/rails tailwindcss:build dartsass:build`
   - Commit and push

**Phase 2: Dependency Updates (Non-Critical)**
3. **Epic 3**: Update workflow actions (10 minutes)
   - Update `actions/checkout` to v6 in all jobs
   - Update `actions/cache` to v5 in lint job
   - Check action changelogs for breaking changes
   - Merge importmap-rails Dependabot PR #3

**Phase 3: Documentation (Optional)**
4. **Epic 4**: Document credentials setup (15 minutes)
   - Test if `RAILS_MASTER_KEY` is actually needed
   - Add documentation to README.md
   - Document when per-environment credentials are needed

### Testing Strategy

**After Epic 1:**
- Push to feature branch
- Verify `scan_ruby` job passes (Brakeman succeeds)
- Manually test game result display in browser

**After Epic 2:**
- Verify `test` job passes (RSpec succeeds)
- Check CI logs for asset compilation time
- Verify no Propshaft errors

**After Epic 3:**
- Verify all jobs pass with updated actions
- Check for deprecation warnings in CI logs
- Verify importmap-rails 2.2.3 works correctly

**After Epic 4:**
- No CI testing needed (documentation only)
- Consider optional: Try removing RAILS_MASTER_KEY to test if needed

### Success Criteria

**Quantitative:**
- All GitHub Actions workflows pass (4/4 jobs green)
- CI run time increase <1 minute
- Zero Brakeman errors
- Zero RSpec failures
- All dependencies up to date

**Qualitative:**
- CI pipeline is reliable and fast
- Asset handling matches production behavior
- Security scanning covers all templates
- Credentials configuration is well-documented
- Future developers understand why things are configured this way

### Dependencies Between Epics

```
Epic 1 (Slim fix)          → Independent, do first
Epic 2 (Asset precompile)  → Independent, do second  
Epic 3 (Action updates)    → Independent, can parallelize
Epic 4 (Documentation)     → Independent, do last
```

**Recommended Branch Strategy:**
- Create feature branch `feature/fix-github-actions`
- Commit Epic 1 and Epic 2 together (they fix the two main failures)
- Commit Epic 3 separately (dependency updates)
- Merge to main after all jobs pass

**Estimated Total Time:** 45-60 minutes

---

**End of Plan**
