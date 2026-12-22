# Architecture: Prefer Claude Opus 5.6 and Claude Sonnet 5.6

## Shape
- Lives: disclosed platform catalogues under `skills/concepts/platforms/`, the catalog index `skills/concepts/PLATFORM-CATALOGS.md`, spawn remap in `skills/concepts/CONCEPT_DELEGATION.md`, Claude install extracts, and the existing catalogue lock scripts.
- Depends on: current rank tables and fallback columns. Prefer slug moves to 5.6; 5.5 and 5 stay fallbacks on the same row.
- Seams: `scripts/test_copilot_catalog.py`, `scripts/validate-skills.ps1`, and `scripts/test-harness-install.sh` lock the prefer names.
- Will not add: a new platform file, a Cursor or Codex slug, Fable, Haiku, or a rank change.

## Neighbourhood
- Opened modules/boundaries: Anthropic rows in Claude Code, GitHub Copilot, and General; Claude Code spawn extracts.
- Major refinement: none. Cursor stays first-party only. Codex stays OpenAI-only.

## Tracker
- Task: MD-1
- Branch: cursor/claude-5-6-catalog-9e95
