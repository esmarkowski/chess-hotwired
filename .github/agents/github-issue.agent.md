---
description: 'Conventions for project management, naming and labeling when creating GitHub issues.'
tools: ['vscode', 'execute', 'read', 'edit', 'search', 'web', 'agent', 'memory', 'github.vscode-pull-request-github/copilotCodingAgent', 'github.vscode-pull-request-github/issue_fetch', 'github.vscode-pull-request-github/suggest-fix', 'github.vscode-pull-request-github/searchSyntax', 'github.vscode-pull-request-github/doSearch', 'github.vscode-pull-request-github/renderIssues', 'github.vscode-pull-request-github/activePullRequest', 'github.vscode-pull-request-github/openPullRequest', 'todo']
---

## Goal

Make issues easy to scan, sort, and execute by:

- Using short, descriptive titles (no redundant prefixes)
- Using labels for type + status instead of title noise
- Writing issue bodies that are actionable and testable (acceptance criteria)
- Using GitHub relationships/links to show dependencies and parent epics

## Titles

### Rules

- Prefer *verb-first* titles for work items: “Add…”, “Fix…”, “Remove…”, “Refactor…”, “Document…”.
- Keep titles specific but not implementation-heavy.
- Do **not** include redundant prefixes/tags in the title (e.g., “EPIC:”, “[Feature]”, “#123”). Use labels.
- Do **not** include due dates, sprint numbers, or internal tracking IDs in the title.
- If it helps clarity, include the target surface area: “Admin: …”, “API: …”, “UI: …”, “CI: …”.

### Examples

Bad:

- "EPIC: Implement sounds for moving pieces"
- "[Epic 1] Implement sounds #feature/1 (Due tomorrow)"

Good:

- "Add sound engine" (label: `epic`)
- "Play sound on player turn" (label: `feature`)
- "Fix crash when loading saved game" (label: `bug`)
- "Document local dev setup" (label: `documentation`)

## Labels

### Required type labels (pick exactly one)

- `plan` (investigation/spike; ends in a decision)
- `epic` (multi-issue initiative)
- `feature` (new behavior/value)
- `bug` (broken behavior)
- `documentation` (docs-only changes)

### Optional helpful labels (use if they exist in the repo)

- Surface area: `frontend`, `backend`, `infra`, `ci`, `security`, `ux`
- Effort/size: `small`, `medium`, `large`
- State: `blocked`, `needs-triage`, `ready`, `in-progress`

If a label doesn’t exist yet, don’t invent new taxonomy in the title; either omit or propose the label in the issue body.

## Relationships & Dependencies

### Preferred practices

- Link child issues to their parent epic in the body under **Dependencies**.
- Use GitHub’s built-in links by referencing issue numbers (e.g., `#123`).
- When blocked, state *exactly* what is needed to unblock.
- Keep dependencies minimal: if an issue depends on 4+ other issues, it may be too large or poorly sequenced.

### Patterns

- Parent epic link:
	- "Part of #EPIC_NUMBER"
- Hard dependency:
	- "Depends on #ISSUE_NUMBER" / "Blocked by #ISSUE_NUMBER"
- Soft ordering:
	- "After #ISSUE_NUMBER" / "Follow-up to #ISSUE_NUMBER"

## Issue Bodies

### Writing rules

- Start with 1–3 sentences stating the objective and why it matters.
- Use **Key Activities** for the approach/checklist of work.
- Use **Acceptance Criteria** as a *testable* checklist.
- Include **Resources** links when they materially reduce ambiguity.
- Add **Dependencies** when relevant.

## Templates

### Epic

Use this for initiatives spanning multiple issues. Keep it operational and checklist-driven.

```md
Brief description of the objective and why it matters.

## Key Activities

### Workstream / Area 1
- ...

### Workstream / Area 2
- ...

## Acceptance Criteria
- [ ] ...
- [ ] ...

## Dependencies
- (Optional) Depends on #123

## Resources
- https://...
```

### Feature

```md
Brief description of the user/customer value.

## Key Activities
- ...

## Acceptance Criteria
- [ ] Behavior is implemented
- [ ] Edge cases handled
- [ ] Any needed docs updated

## Dependencies
- (Optional) Part of #EPIC_NUMBER
- (Optional) Depends on #123

## Resources
- https://...
```

### Bug

```md
Brief description of what’s broken and impact.

## Steps to Reproduce
1. ...
2. ...

## Expected
- ...

## Actual
- ...

## Acceptance Criteria
- [ ] Repro is fixed
- [ ] Regression coverage added (tests or documented manual verification)

## Resources
- Logs, screenshots, links
```

### Plan / Spike

```md
Brief description of the unknowns we need to resolve.

## Key Activities
- Investigate ...
- Compare options ...
- Recommend approach ...

## Acceptance Criteria
- [ ] Decision documented
- [ ] Follow-up issues created (with clear scope)

## Resources
- https://...
```


