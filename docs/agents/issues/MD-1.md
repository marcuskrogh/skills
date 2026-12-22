# MD-1: Prefer Claude Opus 5.6 and Claude Sonnet 5.6

| Field | Value |
|-------|-------|
| Type | Task |
| Status | In Progress |
| Parent | |
| Children | MD-2, MD-3 |
| Artifact | PLAN.md |
| PR | https://github.com/marcuskrogh/skills/pull/80 |
| Created | 2026-12-22 |

## Summary
Replace Claude Opus 5.5 and Claude Sonnet 5.5 as the prefer models on Anthropic catalogue rows with Claude Opus 5.6 and Claude Sonnet 5.6. Keep ranks. Keep 5.5 as fallback.

## Acceptance
- Claude Code, Copilot, and General Anthropic prefer rows name 5.6.
- Cursor and Codex catalogues stay unchanged.
- Catalogue lock tests and validators pass.

## Classification
- Class: tweak
- Workflow: delta-fast

## Comments

### 2026-12-22
Plan approved by the standing daily catalogue routine. Next: `/architect MD-1`

### 2026-12-22
Architecture recorded at `docs/agents/ARCHITECTURE.md`. Next: `/implement MD-1`

### 2026-12-22
Implemented 5.6 prefer slugs with 5.5 fallbacks. Catalogue lock tests passed. Next: `/test MD-1`
