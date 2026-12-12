# Issues

| Key | Type | Title | Status | Parent | Artifact | Next |
|-----|------|-------|--------|--------|----------|------|
| MD-1 | Task | GPT-6.3 Astra catalogue ceilings | Done | | docs/agents/PLAN.md | Done — MD-1 |
| MD-2 | Sub-task | Update catalogue ceilings and lock tests | Done | MD-1 | docs/agents/PLAN.md | Done — MD-1 |

## Log

### 2026-12-12
Define outcome: ready. Class tweak, template delta-fast. No ticket framework is named, so statuses stay To Do, In Progress, In Review, and Done. Next: `/architect MD-1` — the catalogue edit has no shape record yet.

### 2026-12-12
Architect outcome: ready. `docs/agents/ARCHITECTURE.md` is on the delivery branch. PR: https://github.com/marcuskrogh/skills/pull/77. Next: `/implement MD-1` — the shape is recorded and the catalogue text is not updated yet.

### 2026-12-12
Implement outcome: built. MD-2 Done. Lock was red (21 checks) then green. `python3 scripts/test_copilot_catalog.py` and `scripts/validate-skills.ps1` exit 0. Next: `/test MD-1` — the catalogue diff is on the branch and the testing pass has not run yet.

### 2026-12-12
Test outcome: ready. Locks cover the pass criteria. `cursor.md` and `claude-code.md` are unchanged against main. No gap closed. Next: `/restructure MD-1` — testing is recorded and the structure pass has not run yet.

### 2026-12-12
Restructure outcome: ready. No catalogue structure breach to extract. Task is In Review. Next: `/review MD-1` — the structure pass is recorded and review has not run yet.

### 2026-12-12
Review outcome: CLEAN. Found 0, fixed 0, discarded 0. The APPROVE review API returned HTTP 403. The review body is a comment on PR 77. Next: Done — MD-1.
