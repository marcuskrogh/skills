# Implementation plan: Prefer Claude Opus 5.6 and Claude Sonnet 5.6

## Summary
- Replace Claude Opus 5.5 and Claude Sonnet 5.5 as the prefer models on every Anthropic catalogue row with Claude Opus 5.6 and Claude Sonnet 5.6.
- Keep cost-first ranks. Keep 5.5 as the prior-generation fallback.
- Standing routine of 2026-12-22 approved this plan. This file records that approval.

## Scope / Decisions / Constraints
- In scope: `skills/concepts/platforms/claude-code.md`, `skills/concepts/platforms/github-copilot.md`, `skills/concepts/platforms/general.md`, `skills/concepts/PLATFORM-CATALOGS.md` rule 9, `skills/concepts/CONCEPT_DELEGATION.md`, `templates/agent-install/harness/claude.md`, `templates/agent-install/global-CLAUDE.block.md`, `scripts/test_copilot_catalog.py`, `scripts/validate-skills.ps1`, `scripts/test-harness-install.sh`.
- Out of scope: `skills/concepts/platforms/cursor.md`, `skills/concepts/platforms/codex.md`, `templates/agent-install/harness/codex.md`. Never add Claude Opus 5.6 or Claude Sonnet 5.6 to Cursor's allowlist. Never add Fable, Haiku, GPT-Ada, GPT-6.2 Cyber, or Kimi K3.2 Flash.
- Claude Code High / manager / Demanding: prefer `claude-opus-5-6` (alias `opus`), fallback `claude-opus-5-5`, older fallback `claude-opus-5`.
- Claude Code Mid / Low / Routine / Moderate: prefer `claude-sonnet-5-6` (alias `sonnet`), fallback `claude-sonnet-5-5`, older fallback `claude-sonnet-5`.
- GitHub Copilot High rank 4 stays Claude Opus, now 5.6, behind Grok 4.7, GPT-6.2 Sol, and Gemini 4 Neon.
- GitHub Copilot Mid rank 4 stays Claude Sonnet, now 5.6, behind GPT-6.1 Terra, Gemini Helium, and GPT-6 Sol.
- General High rank 6 stays Claude Opus 5.6 with slugs `claude-opus-5-6`, `claude-opus-5-5`, `claude-opus-5`.
- General Mid rank 4 stays Claude Sonnet 5.6 with slugs `claude-sonnet-5-6`, `sonnet`, `claude-sonnet-5-5`, `claude-sonnet-5`.
- Same token prices as 5.5. Ranks do not move.
- Rules 1-8 and 10 in `PLATFORM-CATALOGS.md` stay unchanged.

## Classification
- Class: tweak
- Confidence: high
- Why: small intentional catalogue delta; prefer slugs change; ranks stay the same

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
- Rationale: localized catalogue tweak; test and harden stay dedicated; focused sequential review

## Inputs
- Research: none
- Model: none
- Sandbox: none

## Pass criteria
- `claude-code.md` High prefer slug is `claude-opus-5-6`; Mid and Low prefer slug is `claude-sonnet-5-6`; 5.5 remains the first fallback.
- `github-copilot.md` High rank 4 is Claude Opus 5.6; Mid rank 4 is Claude Sonnet 5.6; cost-split prose names Opus 5.6.
- `general.md` High rank 6 is Claude Opus 5.6; Mid rank 4 is Claude Sonnet 5.6.
- `PLATFORM-CATALOGS.md` rule 9 names `claude-opus-5-6` and `claude-sonnet-5-6` with `claude-opus-5-5` / `claude-sonnet-5-5` fallbacks.
- `CONCEPT_DELEGATION.md`, Claude install templates, `scripts/test_copilot_catalog.py`, `scripts/validate-skills.ps1`, and `scripts/test-harness-install.sh` name the 5.6 prefer slugs.
- `cursor.md`, `codex.md`, and `templates/agent-install/harness/codex.md` stay unchanged.
- `python3 scripts/test_copilot_catalog.py`, `python3 scripts/test_pipelines.py`, `pwsh scripts/validate-skills.ps1`, and `bash scripts/test-harness-install.sh` pass.

## Work packages
1. Update Anthropic prefer rows, delegation, and Claude install templates to 5.6 with 5.5 fallbacks.
2. Update catalogue lock tests, validators, and the Claude install grep so they fail if 5.5 stays the prefer slug.

## Open items
- none

## Tracker
- Provider: markdown
- Story: none
- Task: MD-1
- Sub-tasks: MD-2, MD-3
- Branch: cursor/claude-5-6-catalog-9e95
- PR: https://github.com/marcuskrogh/skills/pull/80
- Classification: tweak
- Workflow: delta-fast

## Next
`/implement MD-1` — apply the 5.6 prefer slugs on the delivery branch
