# Architecture: GPT-6.3 Astra catalogue ceilings

## Shape
- Lives: the existing platform catalogue pages and the string locks that read them. Codex cost-split prose, Copilot cost-split prose, General high row 5 and selection note 2, `PLATFORM-CATALOGS.md` rule 1, `scripts/test_copilot_catalog.py`, and the matching needles in `scripts/validate-skills.ps1`.
- Depends on: the pass criteria in `docs/agents/PLAN.md`. No new module and no new rank row.
- Seams: the lock tests read the catalogue files as text. No new injectable boundary.
- Will not add: a ranked Astra or Neon row, an edit to `cursor.md` or `claude-code.md`, an edit to `templates/agent-install/harness/codex.md`, or any other model slug.

## Neighbourhood
- Opened modules/boundaries: platform catalogue markdown and the existing catalogue lock scripts.
- Major refinement: none. The ceiling sentences stay in the files that already name these ceilings.

## Tracker
- Task: MD-1
- Branch: md-1-gpt-6-3-astra-catalog
- PR: https://github.com/marcuskrogh/skills/pull/77
