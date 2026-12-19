# MD-1: Add Gemini Helium to Copilot and General catalogues

| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Review |
| Parent | |
| Children | MD-2, MD-3 |
| Artifact | PLAN.md |
| PR | https://github.com/marcuskrogh/skills/pull/79 |
| Created | 2026-12-19 |

## Summary
Add Gemini Helium (`gemini-helium`) to the GitHub Copilot and General mid-capability catalogues. Keep GPT-6.1 Terra as the mid workhorse and Gemini 4 Neon as the high Google ceiling. Replace General's Gemini 3.8 Flash mid row.

## Acceptance
- Copilot mid rank 2 is Gemini Helium with slug `gemini-helium`.
- General mid Google row prefers Gemini Helium with fallback `gemini-4-hydrogen`.
- Cursor, Claude Code, and Codex catalogues stay unchanged.
- Catalogue lock tests pass.

## Comments

### 2026-12-19
Definition started from the daily catalogue update. Alignment used the verified 2026-12-18 facts in the request.

PLAN.md written. Class tweak, template delta-fast. Branch `cursor/gemini-helium-catalog-2592`. PR https://github.com/marcuskrogh/skills/pull/79

Next: `/architect MD-1`

### 2026-12-19
ARCHITECTURE.md recorded on the delivery branch. Shape stamp: catalogue tables and lock scripts only.

Next: `/implement MD-1`

### 2026-12-19
Implement built. Copilot mid rank 2 and General mid rank 2 now prefer Gemini Helium (`gemini-helium`). GPT-6.1 Terra stays mid rank 1. Gemini 4 Neon stays the high Google ceiling. Catalogue lock tests passed.

Next: `/test MD-1`

### 2026-12-19
Testing pass: `python3 scripts/test_copilot_catalog.py`, `python3 scripts/test_pipelines.py`, and `scripts/validate-skills.ps1` passed. Pass-criteria rows are locked in those scripts. CRAP on `scripts/test_copilot_catalog.py` `main` is a flat check list (complexity 8); no extract. Working surfaces: none.

Next: `/restructure MD-1`

### 2026-12-19
Restructure: catalogue tables and lock scripts keep the existing shape. No catalog breach in the changed hunks.

Next: `/review MD-1`

### 2026-12-19
Review CLEAN. Depth focused, lasers sequential, review.mode single. Found/fixed/discarded: 0/0/1. GitHub review publish returned 403; outcome recorded on the PR comment.

Next: `/ship MD-1`
