# Implementation plan: Add Gemini Helium to Copilot and General catalogues

## Summary
- Add Google Gemini Helium (`gemini-helium`) to the GitHub Copilot and General mid-capability catalogues after its 2026-12-18 release and Copilot GA.
- Keep GPT-6.1 Terra as the mid workhorse. Rank Helium ahead of GPT-6 Sol and Claude Sonnet 5.5 on cost and Artificial Analysis Intelligence Index v5.1.
- Replace the General mid Google row that still prefers Gemini 3.8 Flash, which Copilot deprecated on 2026-12-14.
- Keep Gemini 4 Neon as the high-capability Google ceiling. Leave Cursor, Claude Code, and Codex catalogues unchanged.

## Scope / Decisions / Constraints
- In: `skills/concepts/platforms/github-copilot.md`, `skills/concepts/platforms/general.md`, catalogue lock tests in `scripts/test_copilot_catalog.py` and `scripts/validate-skills.ps1`, and any other extract that still names Gemini 3.8 Flash as a General mid prefer slug.
- Out: `skills/concepts/platforms/cursor.md`, `claude-code.md`, `codex.md`. Do not add Claude Fable 5 or Claude Haiku. Do not add Gemini 4 Hydrogen as a Copilot ranked or fallback slug; Copilot locks currently omit Hydrogen.
- Copilot slug: `gemini-helium`, matching the existing `gemini-4-neon` picker convention.
- Copilot mid order after the change: rank 1 GPT-6.1 Terra (`$1/$5`), rank 2 Gemini Helium (`$1.50/$7.50`), rank 3 GPT-6 Sol (`$2/$10`), rank 4 Claude Sonnet 5.5 (`$2/$10`).
- General mid order after the change: rank 1 GPT-6.1 Terra, rank 2 Gemini Helium with fallback `gemini-4-hydrogen`, rank 3 GPT-6 Sol, rank 4 Claude Sonnet 5.5. Qwen and Muse stay at ranks 5 and 6 because Helium replaces the Flash row and Sol moves from rank 2 to rank 3.
- Cost split on Copilot stays Luna / GPT-6.1 Terra / Grok then GPT-6.2 Sol. Moderate work still prefers Terra.
- `PLATFORM-CATALOGS.md` keeps Gemini 4 Neon as the preferred capability ceiling. Helium is a mid pick, not a new ceiling.
- Copilot install extract keeps GPT-6.1 Terra for moderate work.
- Hard rules stay: cost-first, catalog-closed, never Fable 5, never Haiku.

## Classification
- Class: tweak
- Confidence: high
- Why: Small intentional catalogue delta. Agents on Copilot and General will pick Gemini Helium for mid work when Terra is absent.

## Workflow
- Template: delta-fast
- Parameters:
  - implement.mode: single
  - implement.verify: tests
  - implement.iteration: one-shot
  - test.mode: dedicated
  - harden.mode: dedicated
  - review.mode: single
  - review.depth: focused
  - review.lasers: sequential
  - side_paths: none
  - sandbox: none
- Chain: architect → implement → test → restructure → review → ship
- Rationale: Localized catalogue and lock-test change. Test and harden stay dedicated. Focused sequential review covers the rank and closed-file risk.

## Inputs
- Research: none
- Model: none
- Sandbox: none

## Pass criteria
- `github-copilot.md` mid rank 1 stays `| 1 | OpenAI | GPT-6.1 Terra |`.
- `github-copilot.md` mid rank 2 lists Gemini Helium and `` `gemini-helium` ``.
- `github-copilot.md` mid rank 3 lists GPT-6 Sol.
- `github-copilot.md` mid rank 4 lists Claude Sonnet 5.5.
- `github-copilot.md` high rank 3 stays Gemini 4 Neon with fallback `gemini-4-carbon`.
- `github-copilot.md` still omits Gemini 4 Hydrogen, Gemini 3.8 Flash, Claude Fable, and Claude Haiku.
- `general.md` mid rank 2 lists Gemini Helium, `` `gemini-helium` ``, and fallback `` `gemini-4-hydrogen` ``.
- `general.md` no longer prefers Gemini 3.8 Flash or `` `gemini-3.8-flash` ``.
- `general.md` high rank 5 stays Gemini 4 Neon with fallback `gemini-4-carbon`.
- `cursor.md`, `claude-code.md`, and `codex.md` stay unchanged and do not gain `gemini-helium`.
- `python3 scripts/test_copilot_catalog.py` passes.
- `scripts/validate-skills.ps1` passes when PowerShell is available.

## Work packages
1. Update Copilot and General mid catalogues for Gemini Helium and the new rank order.
2. Update catalogue lock tests and validator rows so the new ranks stay locked and closed files stay closed.

## Open items
- none

## Tracker
- Provider: markdown
- Task: MD-1
- Sub-tasks: MD-2, MD-3
- Branch: cursor/gemini-helium-catalog-2592
- PR: https://github.com/marcuskrogh/skills/pull/79

## Next
`/test MD-1` — lock the Helium catalogue ranks against the pass criteria
- Classification: tweak
- Workflow: delta-fast
