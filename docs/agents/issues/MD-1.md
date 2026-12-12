# MD-1: GPT-6.3 Astra catalogue ceilings

| Field | Value |
|-------|-------|
| Type | Task |
| Status | To Do |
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

## Next
`/implement MD-1` — the shape is recorded and the catalogue text is not updated yet
