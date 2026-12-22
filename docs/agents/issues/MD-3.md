# MD-3: Lock the 5.6 prefer slugs in tests and validators

| Field | Value |
|-------|-------|
| Type | Sub-task |
| Status | To Do |
| Parent | MD-1 |
| Children | |
| Artifact | PLAN.md |
| PR | |
| Created | 2026-12-22 |

## Summary
Update `scripts/test_copilot_catalog.py`, `scripts/validate-skills.ps1`, and `scripts/test-harness-install.sh` so they require the 5.6 prefer slugs.

## Acceptance
- Catalogue lock tests fail if 5.5 remains the prefer name.
- Validators accept 5.5 only as a fallback beside 5.6.

## Comments
