# Implementation plan: GPT-6.3 Astra catalogue ceilings

## Summary
- The catalogue owner (Software Assistant) approved this plan on 2026-12-12 and said not to repeat the readiness prompt.
- Where GPT-6.2 Astra is the OpenAI capability ceiling, name GPT-6.3 Astra (`gpt-6.3-astra`) and keep `gpt-6.2-astra` as the prior slug. It stays a ceiling: pass it only after `gpt-6.2-sol` is insufficient on the same package.
- In `general.md` and `PLATFORM-CATALOGS.md`, replace Gemini 4 Argon with Gemini 4 Neon (`gemini-4-neon`, fallback `gemini-4-carbon`) so those files match `github-copilot.md`.
- Rank order stays: GPT-6.2 Sol is the high prefer, GPT-6.1 Terra is mid rank 1, GPT-6 Luna is low.

## Scope / Decisions / Constraints
- In: `skills/concepts/platforms/codex.md`, `skills/concepts/platforms/github-copilot.md`, `skills/concepts/platforms/general.md`, `skills/concepts/PLATFORM-CATALOGS.md`, and the catalogue lock tests that assert those strings (`scripts/test_copilot_catalog.py` and the matching needles in `scripts/validate-skills.ps1`).
- Out: `skills/concepts/platforms/cursor.md` and `skills/concepts/platforms/claude-code.md`. Cursor workers stay first-party Composer and Grok, with no `*-fast` slugs. Claude Code stays Anthropic-only. Codex stays OpenAI-only.
- Out: any other model row, including Fable 5 and Haiku. Do not add a new rank for Astra or Neon.
- Out: `templates/agent-install/harness/codex.md`. The approved file list does not include the install extract. It keeps `gpt-6.2-astra`. `scripts/test-harness-install.sh` stays as it is.
- Cost-first and catalog-closed. Facts verified 2026-12-12: OpenAI released GPT-6.3 Astra on 2026-12-11 (`gpt-6.3-astra`, same price as GPT-6.2 Astra). GitHub Copilot lists it GA the same day. Gemini 4 Argon is deprecated in GitHub Copilot on 2026-12-14. Copilot already prefers Gemini 4 Neon (PR #76).
- Behaviour: agents that load these catalogues select `gpt-6.3-astra` as the OpenAI ceiling and `gemini-4-neon` as the preferred Gemini ceiling in General and the index. They do not select those ceilings while `gpt-6.2-sol` (or the efficient picks already named) is sufficient.

## Classification
- Class: tweak
- Confidence: high
- Why: Small intentional catalogue behaviour change. The previous text matched the prior release. This is not a defect repair, a measured implementation swap, or structure-only docs.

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
- Rationale: One localized catalogue concern. delta-fast keeps a single implementer, dedicated test, dedicated restructure, and sequential focused review. No sandbox: the change is catalogue text and string locks, not an inspectable UI or method.

## Inputs
- Research: none
- Model: none
- Sandbox: none

## Pass criteria
- `skills/concepts/platforms/codex.md` names GPT-6.3 Astra (`gpt-6.3-astra`) as the capability ceiling and `gpt-6.2-astra` as the prior slug, and still passes that ceiling only after `gpt-6.2-sol` is insufficient. High rank 1 stays GPT-6.2 Sol (`gpt-6.2-sol` / `gpt-6.1-sol`). Mid rank 1 stays GPT-6.1 Terra. Low rank 1 stays GPT-6 Luna.
- `skills/concepts/platforms/github-copilot.md` names GPT-6.3 Astra (`gpt-6.3-astra`) as the OpenAI ceiling with prior slug `gpt-6.2-astra`, passed only after `gpt-6.2-sol` is insufficient. High rank 2 stays GPT-6.2 Sol. Mid rank 1 stays GPT-6.1 Terra. Low rank 1 stays GPT-6 Luna. Gemini 4 Neon stays the preferred ceiling (`gemini-4-neon`, fallback `gemini-4-carbon`).
- `skills/concepts/platforms/general.md` high row 5 is Gemini 4 Neon (`gemini-4-neon`, fallback `gemini-4-carbon`). Selection note 2 names Gemini 4 Neon and GPT-6.3 Astra (`gpt-6.3-astra`, prior `gpt-6.2-astra`). The file does not contain `gemini-4-argon`. Other row ranks stay.
- `skills/concepts/PLATFORM-CATALOGS.md` rule 1 names Gemini 4 Neon (`gemini-4-neon`, fallback `gemini-4-carbon`) as the preferred capability ceiling and GPT-6.3 Astra (`gpt-6.3-astra`, prior `gpt-6.2-astra`) as a ceiling used only after `gpt-6.2-sol` is insufficient. The file does not contain `gemini-4-argon`.
- `scripts/test_copilot_catalog.py` checks those slugs and fails if `gemini-4-argon` remains in `general.md` or `PLATFORM-CATALOGS.md`. `python3 scripts/test_copilot_catalog.py` exits 0. `scripts/validate-skills.ps1` needles that locked the old Argon and GPT-6.2 Astra ceiling strings match the new text.
- `skills/concepts/platforms/cursor.md` and `skills/concepts/platforms/claude-code.md` are unchanged.

## Work packages
1. Replace the OpenAI ceiling and the Gemini Argon ceiling in the four catalogue files, and update the lock tests that assert those strings.

## Open items
- None.

## Tracker
- Provider: markdown
- Story: none
- Task: MD-1
- Sub-tasks: MD-2
- Branch: md-1-gpt-6-3-astra-catalog
- PR: https://github.com/marcuskrogh/skills/pull/77
- Classification: tweak
- Workflow: delta-fast

## Next
`/test MD-1` — the catalogue diff is on the branch and the testing pass has not run yet
