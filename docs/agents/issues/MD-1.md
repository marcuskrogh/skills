# MD-1: GPT-6.3 Astra catalogue ceilings

| Field | Value |
|-------|-------|
| Type | Task |
| Status | Done |
| Parent | |
| Children | MD-2 |
| Artifact | docs/agents/PLAN.md |
| PR | https://github.com/marcuskrogh/skills/pull/77 |
| Created | 2026-12-12 |
| Classification | tweak |
| Workflow | delta-fast |
| Chain | architect → implement → test → restructure → review → ship |

## Summary

Update the platform catalogues so GPT-6.3 Astra (`gpt-6.3-astra`) is the OpenAI capability ceiling, with `gpt-6.2-astra` as the prior slug, and so General and the catalogue index name Gemini 4 Neon instead of Gemini 4 Argon. Rank order stays. The catalogue owner approved the plan on 2026-12-12.

## Acceptance

- Codex, GitHub Copilot, General, and `PLATFORM-CATALOGS.md` name `gpt-6.3-astra` as the OpenAI ceiling and `gpt-6.2-astra` as the prior slug, used only after `gpt-6.2-sol` is insufficient.
- `general.md` and `PLATFORM-CATALOGS.md` name `gemini-4-neon` with fallback `gemini-4-carbon` and do not contain `gemini-4-argon`.
- `python3 scripts/test_copilot_catalog.py` exits 0, and the catalogue needles in `scripts/validate-skills.ps1` match the new strings.
- `cursor.md` and `claude-code.md` are unchanged.

## Comments

### 2026-12-12
Define outcome: ready. Class tweak, template delta-fast, sandbox none. No ticket framework is named, so statuses stay To Do, In Progress, In Review, and Done.

### 2026-12-12
Architect outcome: ready. Shape stamp is `docs/agents/ARCHITECTURE.md`. Task stays To Do.

### 2026-12-12
Implement outcome: built. MD-2 is Done. The new lock was red on the previous catalogue text (21 checks), then green after the ceiling edits. `python3 scripts/test_copilot_catalog.py` exits 0. `scripts/validate-skills.ps1` exits 0. `scripts/test_pipelines.py` and `scripts/test-harness-install.sh` exit 0.

Package report:
tests_added_or_updated: scripts/test_copilot_catalog.py, scripts/validate-skills.ps1
spec_locks: each MD-1 pass-criteria row maps to those two lock scripts
how_to_run: python3 scripts/test_copilot_catalog.py; pwsh -NoProfile -File scripts/validate-skills.ps1
result: pass
working_surfaces: none — catalogue markdown and string locks, no startable app
coverage_notes: lock checks assert the new slugs and the absence of gemini-4-argon
testability_notes: tests read the catalogue files as text; no new seam
structure_notes: ceiling sentences stay in the existing pages; no new module
crap: scripts/test_copilot_catalog.py main complexity 8, nested false, shape flat; no-coverage CRAP 72 is the guide score, not a nested conditional
smells_fixed: none

### 2026-12-12
Test outcome: ready. Task stays In Progress. Touched paths are the four catalogue files plus `scripts/test_copilot_catalog.py` and `scripts/validate-skills.ps1`. Each pass-criteria row has a lock in those scripts. `git diff main -- skills/concepts/platforms/cursor.md skills/concepts/platforms/claude-code.md` is empty. CRAP on `main` is complexity 8, nested false, shape flat. The no-coverage score is 72 and is not a nested conditional. No working surface. No gap to close.

### 2026-12-12
Restructure outcome: ready. Task is In Review. Touched units are catalogue sentences and `main` in `scripts/test_copilot_catalog.py`. `main` is a flat assertion list, complexity 8, nested false. That matches this script's existing shape, so it stays. No named smell in the changed hunks. No new module.

### 2026-12-12
Review outcome: CLEAN. Depth focused, lasers sequential. Core and Architecture lasers returned no findings. Integration skipped: no contract change. Found 0, fixed 0, discarded 0. GitHub rejected the APPROVE review API (HTTP 403). The review body is the comment on https://github.com/marcuskrogh/skills/pull/77.

### 2026-12-12
Ship closeout. Changelog skipped: this is an agent catalogue change, and catalogue ships #75 and #76 did not add a changelog row. Next: Done.

## Next
Done — MD-1
