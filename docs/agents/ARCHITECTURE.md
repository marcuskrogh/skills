# Architecture: Add Gemini Helium to Copilot and General catalogues

## Shape
- Lives: disclosed platform catalogues `skills/concepts/platforms/github-copilot.md` and `skills/concepts/platforms/general.md`, plus the existing lock scripts `scripts/test_copilot_catalog.py` and `scripts/validate-skills.ps1`.
- Depends on: `skills/concepts/PLATFORM-CATALOGS.md` rank rules. Platform files stay the only prefer/fallback source for their harness.
- Seams: ranked markdown tables and the lock scripts that read those exact rows. No new module, type, or runtime path.
- Will not add: a Cursor, Claude Code, or Codex Helium row; a Copilot Gemini 4 Hydrogen row; a new ceiling in `PLATFORM-CATALOGS.md`; Fable 5; Haiku.

## Neighbourhood
- Opened modules/boundaries: Copilot mid table, General mid table, and the validator rows that lock those tables.
- Major refinement: none. Keep the current table shape. Shift later mid ranks down by one when Helium is inserted at rank 2.

## Tracker
- Task: MD-1
- Branch: cursor/gemini-helium-catalog-2592

## Next
`/test MD-1` — lock the Helium catalogue ranks against the pass criteria
