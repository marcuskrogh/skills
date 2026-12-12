# MD-2: Update catalogue ceilings and lock tests

| Field | Value |
|-------|-------|
| Type | Sub-task |
| Status | Done |
| Parent | MD-1 |
| Children | |
| Artifact | docs/agents/PLAN.md |
| PR | |
| Created | 2026-12-12 |

## Summary

Replace the OpenAI ceiling and the Gemini Argon ceiling in the four catalogue files, and update the lock tests that assert those strings.

## Acceptance

- The four catalogue files match the MD-1 pass criteria.
- `python3 scripts/test_copilot_catalog.py` exits 0.

## Comments

### 2026-12-12
Created with MD-1. One package.

### 2026-12-12
Done. Catalogue ceilings and lock tests match the MD-1 pass criteria. `python3 scripts/test_copilot_catalog.py` exits 0.
