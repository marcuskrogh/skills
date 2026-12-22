# Platform catalogs (delegation)

Disclosed reference for [CONCEPT_DELEGATION](CONCEPT_DELEGATION.md). Load when
scoring difficulty and picking a worker model. Ranks are preference order for
**this skills repo**; WORKSPACE or skill overrides win when present.

**Progressive disclosure:** after detecting the harness, read **only** that
platform file below. Use General only when the harness is unknown (not Cursor /
Claude Code / Codex / Copilot). An incomplete Task `model` enum is not unknown
— stay on the detected file and remap.

## Catalog rules

1. **Efficiency first** — rank by capability per cost, not peak score. A higher
   benchmark at several times the price is a worse rank. **Grok 4.7**, **GPT-6.2
   Sol** (`gpt-6.2-sol`), and **GPT-6.1 Terra** (`gpt-6.1-terra`) are the efficient picks.
   **Gemini 4 Neon** (`gemini-4-neon`, fallback `gemini-4-carbon`) is the preferred capability ceiling.
   **GPT-6.3 Astra** (`gpt-6.3-astra`, prior slug `gpt-6.2-astra`) and **Claude Opus** remain ceilings: use Opus only after the
   efficient pick for that tier is insufficient. Pass `gpt-6.3-astra` only after `gpt-6.2-sol` is insufficient on the same package. One workhorse may
   cover both **low** and **mid**. Do not add a brand that costs more for a
   small score gain.
2. **One prefer slug per provider** per category. Sol and Terra may share a
   category only as prefer plus the slug used when that prefer is absent.
   Prior generations stay on that row's fallback slug.
3. **Catalog-closed** — pick only prefer/fallback slugs from the loaded platform
   file. Do not invent, family-resolve, or “upgrade” to a model the harness
   lists but the platform file does not.
4. **Never Fable 5** — do not select Claude Fable 5 (`fable`, `claude-fable-5`,
   thinking variants, or aliases like `best` that resolve to Fable).
5. **Never Haiku** — do not select Claude Haiku (any version) for workers or
   managers.
6. Fast / mini / prior-gen variants are **fallbacks for the same row**, not
   separate ranked picks — **except on Cursor**, which forbids `*-fast` entirely
   (see rule 8).
7. **Same slug for low and mid** is allowed (and preferred when cost-optimal).
   If low and mid resolve to the same model, an insufficient report escalates
   **directly to high**.
8. **Cursor first-party** — on Cursor (Desktop, Cloud, CLI, Mobile), the platform file
   is a closed allowlist of **Composer** and **Cursor Grok** slugs only
   (`composer-2.5`, `cursor-grok-4.6-high`). Only slugs with a `composer-` or
   `cursor-grok-` prefix are provably Cursor Models; bare `grok-*` and
   third-party picker slugs bill **Other Models**. No `*-fast` variants. The
   allowlist covers every `Task` type (`computerUse`, `videoReview`, …).
   Never pass a third-party, bare `grok-*`, or fast slug on Cursor — remap to
   the category's catalog slug. If `cursor-grok-4.6-high` is absent from the
   Task enum, pass `composer-2.5`. Never omit `model` or pass `inherit`. When
   a type would still run a third-party default, keep the work on the manager.
9. **Claude Code subscription** — on Claude Code, the platform file is a closed
   allowlist of subscription Anthropic slugs (`claude-opus-5-6`, `claude-sonnet-5-6`,
   with `claude-opus-5-5` / `claude-sonnet-5-5` fallbacks, then `claude-opus-5` /
   `claude-sonnet-5`). Never omit `model` or
   pass `inherit`. Never pass API-rate, Fable, or Haiku slugs.
10. **Codex and Copilot explicit model** — on Codex and GitHub Copilot, never
   omit `model` or pass `inherit` when the harness exposes per-worker `model`.
   Pass the category's catalog slug from the loaded platform file.

## Platforms

| Harness | File |
|---------|------|
| Cursor | [platforms/cursor.md](platforms/cursor.md) |
| Claude Code | [platforms/claude-code.md](platforms/claude-code.md) |
| Codex (OpenAI) | [platforms/codex.md](platforms/codex.md) |
| GitHub Copilot | [platforms/github-copilot.md](platforms/github-copilot.md) |
| General / unknown | [platforms/general.md](platforms/general.md) |
