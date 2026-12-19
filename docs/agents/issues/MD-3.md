# MD-3: Lock Gemini Helium catalogue ranks in tests

| Field | Value |
|-------|-------|
| Type | Sub-task |
| Status | To Do |
| Parent | MD-1 |
| Children | |
| Artifact | PLAN.md |
| PR | https://github.com/marcuskrogh/skills/pull/79 |
| Created | 2026-12-19 |

## Summary
Update `scripts/test_copilot_catalog.py` and `scripts/validate-skills.ps1` so Helium ranks stay locked and closed platform files stay closed.

## Acceptance
- Catalogue lock tests fail if Helium is missing or ranked behind GPT-6 Sol.
- Closed files still omit `gemini-helium`.

## Comments
