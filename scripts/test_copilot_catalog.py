#!/usr/bin/env python3
"""Lock catalogue ceilings and mid ranks: Gemini 4 Neon, Gemini Helium, and GPT-6.3 Astra after GPT-6.2 Sol."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
COPILOT = ROOT / "skills" / "concepts" / "platforms" / "github-copilot.md"
GENERAL = ROOT / "skills" / "concepts" / "platforms" / "general.md"
INDEX = ROOT / "skills" / "concepts" / "PLATFORM-CATALOGS.md"
CLOSED = (
    ROOT / "skills" / "concepts" / "platforms" / "cursor.md",
    ROOT / "skills" / "concepts" / "platforms" / "claude-code.md",
    ROOT / "skills" / "concepts" / "platforms" / "codex.md",
)

RANK2 = "| 2 | OpenAI | GPT-6.2 Sol | efficient OpenAI demanding pick (`gpt-6.2-sol`); fallback `gpt-6.1-sol` |"
RANK3 = "| 3 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); fallback `gemini-4-carbon` |"
RANK4 = "| 4 | Anthropic | Claude Opus 5.6 | ceiling after Gemini 4 Neon is insufficient |"
COST = "Gemini 4 Neon is the preferred capability ceiling."
INSTALL = ROOT / "templates" / "agent-install" / "harness" / "copilot.md"
ASTRA = "Opus 5.6 and GPT-6.3 Astra"
ASTRA_SLUG = "`gpt-6.3-astra`"
ASTRA_PRIOR = "`gpt-6.2-astra`"
ASTRA_AFTER_SOL = "only after `gpt-6.2-sol` is insufficient"
CODEX = ROOT / "skills" / "concepts" / "platforms" / "codex.md"
GENERAL_NEON = (
    "| 5 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); "
    "fallback `gemini-4-carbon` |"
)
CODEX_HIGH = "| 1 | OpenAI | GPT-6.2 Sol | `gpt-6.2-sol` | `gpt-6.1-sol` |"
CODEX_MID = "| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra` | `gpt-6-sol` |"
CODEX_LOW = "| 1 | OpenAI | GPT-6 Luna | `gpt-6-luna` | `gpt-5.6-luna` |"
COPILOT_MID = "| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra`; efficient workhorse |"
COPILOT_MID_HELIUM = "| 2 | Google | Gemini Helium | `gemini-helium`; when GPT-6.1 Terra is absent |"
COPILOT_MID_SOL = "| 3 | OpenAI | GPT-6 Sol | when GPT-6.1 Terra and Gemini Helium are absent |"
COPILOT_MID_SONNET = "| 4 | Anthropic | Claude Sonnet 5.6 | when the OpenAI and Google rows are absent |"
COPILOT_LOW = "| 1 | OpenAI | GPT-6 Luna | value worker |"
GENERAL_SOL = "| 2 | OpenAI | GPT-6.2 Sol | `gpt-6.2-sol`, `gpt-6.1-sol` |"
GENERAL_TERRA = "| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra` |"
GENERAL_HELIUM = "| 2 | Google | Gemini Helium | `gemini-helium`, `gemini-4-hydrogen` |"
GENERAL_MID_SOL = "| 3 | OpenAI | GPT-6 Sol | `gpt-6-sol` |"
GENERAL_OPUS = (
    "| 6 | Anthropic | Claude Opus 5.6 | `claude-opus-5-6`, `claude-opus-5-5`, "
    "`claude-opus-5` — ceiling; worse efficiency than Grok or GPT-6.2 Sol |"
)
GENERAL_SONNET = (
    "| 4 | Anthropic | Claude Sonnet 5.6 | `claude-sonnet-5-6`, `sonnet`, "
    "`claude-sonnet-5-5`, `claude-sonnet-5` |"
)
CLAUDE_OPUS = "| 1 | Anthropic | Claude Opus 5.6 | `claude-opus-5-6` / `opus` | `claude-opus-5-5` / `claude-opus-5` |"
CLAUDE_SONNET = "| 1 | Anthropic | Claude Sonnet 5.6 | `claude-sonnet-5-6` / `sonnet` | `claude-sonnet-5-5` / `claude-sonnet-5` |"
GENERAL_LUNA = "| 1 | OpenAI | GPT-6 Luna | `gpt-6-luna`, `gpt-5.6-luna` |"
INDEX_NEON = (
    "Gemini 4 Neon** (`gemini-4-neon`, fallback `gemini-4-carbon`) "
    "is the preferred capability ceiling"
)
UNTOUCHED = (
    ROOT / "skills" / "concepts" / "platforms" / "cursor.md",
    ROOT / "skills" / "concepts" / "platforms" / "claude-code.md",
)

ABSENT_FROM_COPILOT = (
    "Gemini 4 Argon",
    "gemini-4-argon",
    "Gemini 4 Hydrogen",
    "gemini-4-hydrogen",
    "Gemini 3.8 Flash",
    "Grok 4.6",
    "Kimi K3",
    "Claude Haiku 4.5",
    "MAI Code 2",
    "MAI Code 2 Flash",
)

ABSENT_FROM_RANKED = (
    "Claude Fable",
    "Claude Haiku",
    "Gemini 4 Argon",
    "Gemini 4 Hydrogen",
    "Gemini 3.8 Flash",
    "Grok 4.6",
    "Kimi K3",
    "MAI Code 2",
    "MAI Code 2 Flash",
)


def main() -> int:
    errors = 0

    def check(ok: bool, label: str) -> None:
        nonlocal errors
        if ok:
            print(f"OK: {label}")
        else:
            print(f"FAIL: {label}")
            errors += 1

    copilot = COPILOT.read_text()
    ranked_at = copilot.find("## High-capability")
    if ranked_at < 0:
        raise SystemExit("missing heading ## High-capability")
    ranked = copilot[ranked_at:]

    check(COST in copilot, "cost split names Gemini 4 Neon as the preferred ceiling")
    check(
        "Gemini 4 Carbon is the preferred capability ceiling." not in copilot,
        "cost split does not name Gemini 4 Carbon as the preferred ceiling",
    )
    check(ASTRA in copilot, "cost split names GPT-6.3 Astra as a ceiling")
    check(ASTRA_SLUG in copilot, "github-copilot.md names gpt-6.3-astra")
    check(ASTRA_PRIOR in copilot, "github-copilot.md keeps gpt-6.2-astra as the prior slug")
    check(ASTRA_AFTER_SOL in copilot, "github-copilot.md passes Astra only after gpt-6.2-sol")
    check("GPT-6.2 Astra" not in copilot, "github-copilot.md does not keep GPT-6.2 Astra as the ceiling name")
    check("GPT-6 Astra" not in copilot, "github-copilot.md does not name GPT-6 Astra")
    check(COPILOT_MID in copilot, "mid rank 1 stays GPT-6.1 Terra")
    check(COPILOT_MID_HELIUM in copilot, "mid rank 2 is Gemini Helium")
    check(COPILOT_MID_SOL in copilot, "mid rank 3 is GPT-6 Sol")
    check(COPILOT_MID_SONNET in copilot, "mid rank 4 is Claude Sonnet 5.6")
    check("Claude Opus 5.5" not in copilot, "github-copilot.md does not keep Claude Opus 5.5 as the prefer name")
    check("Claude Sonnet 5.5" not in copilot, "github-copilot.md does not keep Claude Sonnet 5.5 as the prefer name")
    check(copilot.count("`gemini-helium`") == 1, "gemini-helium appears once")
    check(COPILOT_LOW in copilot, "low rank 1 stays GPT-6 Luna")
    check(RANK2 in copilot, "high rank 2 is GPT-6.2 Sol")
    check(RANK3 in copilot, "high rank 3 is Gemini 4 Neon with a Carbon fallback")
    check(RANK4 in copilot, "Opus row follows Neon and does not name Argon")
    check(copilot.count("`gemini-4-neon`") == 1, "gemini-4-neon appears once")
    check(copilot.count("`gemini-4-carbon`") == 1, "gemini-4-carbon appears once, as the fallback")

    for needle in ABSENT_FROM_COPILOT:
        check(needle not in copilot, f"github-copilot.md omits {needle}")

    for needle in ABSENT_FROM_RANKED:
        check(needle not in ranked, f"ranked Copilot rows omit {needle}")

    general = GENERAL.read_text()
    check(GENERAL_NEON in general, "general.md high row 5 is Gemini 4 Neon with a Carbon fallback")
    check(GENERAL_SOL in general, "general.md high rank 2 stays GPT-6.2 Sol")
    check(GENERAL_TERRA in general, "general.md mid rank 1 stays GPT-6.1 Terra")
    check(GENERAL_HELIUM in general, "general.md mid rank 2 is Gemini Helium with a Hydrogen fallback")
    check(GENERAL_MID_SOL in general, "general.md mid rank 3 is GPT-6 Sol")
    check(GENERAL_OPUS in general, "general.md high rank 6 is Claude Opus 5.6")
    check(GENERAL_SONNET in general, "general.md mid rank 4 is Claude Sonnet 5.6")
    check("Claude Opus 5.5" not in general, "general.md does not keep Claude Opus 5.5 as the prefer name")
    check("Claude Sonnet 5.5" not in general, "general.md does not keep Claude Sonnet 5.5 as the prefer name")
    check("Gemini 3.8 Flash" not in general, "general.md does not prefer Gemini 3.8 Flash")
    check("gemini-3.8-flash" not in general, "general.md does not contain gemini-3.8-flash")
    check("gemini-3.6-flash" not in general, "general.md does not contain gemini-3.6-flash")
    check(GENERAL_LUNA in general, "general.md low rank 1 stays GPT-6 Luna")
    check(ASTRA_SLUG in general, "general.md names gpt-6.3-astra")
    check(ASTRA_PRIOR in general, "general.md keeps gpt-6.2-astra as the prior slug")
    check(ASTRA_AFTER_SOL in general, "general.md passes Astra only after gpt-6.2-sol")
    check("gemini-4-argon" not in general, "general.md does not contain gemini-4-argon")
    check("Gemini 4 Argon" not in general, "general.md does not name Gemini 4 Argon")
    check("GPT-6.2 Astra" not in general, "general.md does not keep GPT-6.2 Astra as the ceiling name")
    check("MAI Code 2" not in general, "general.md does not gain MAI Code 2")

    index = INDEX.read_text()
    check(INDEX_NEON in index, "PLATFORM-CATALOGS.md rule 1 names Gemini 4 Neon")
    check("**GPT-6.3 Astra**" in index, "PLATFORM-CATALOGS.md names GPT-6.3 Astra as a ceiling")
    check(ASTRA_SLUG in index, "PLATFORM-CATALOGS.md names gpt-6.3-astra")
    check(ASTRA_PRIOR in index, "PLATFORM-CATALOGS.md keeps gpt-6.2-astra as the prior slug")
    check(ASTRA_AFTER_SOL in index, "PLATFORM-CATALOGS.md passes Astra only after gpt-6.2-sol")
    check("gemini-4-argon" not in index, "PLATFORM-CATALOGS.md does not contain gemini-4-argon")
    check("Gemini 4 Argon" not in index, "PLATFORM-CATALOGS.md does not name Gemini 4 Argon")
    check("GPT-6.2 Astra" not in index, "PLATFORM-CATALOGS.md does not keep GPT-6.2 Astra as the ceiling name")
    check("GPT-6 Astra" not in index, "PLATFORM-CATALOGS.md does not name GPT-6 Astra")
    check("MAI Code 2" not in index, "PLATFORM-CATALOGS.md does not gain MAI Code 2")
    check("`claude-opus-5-6`" in index, "PLATFORM-CATALOGS.md rule 9 names claude-opus-5-6")
    check("`claude-sonnet-5-6`" in index, "PLATFORM-CATALOGS.md rule 9 names claude-sonnet-5-6")
    check("`claude-opus-5-5`" in index, "PLATFORM-CATALOGS.md rule 9 keeps claude-opus-5-5 as a fallback")
    check("`claude-sonnet-5-5`" in index, "PLATFORM-CATALOGS.md rule 9 keeps claude-sonnet-5-5 as a fallback")
    check("`claude-opus-5`" in index, "PLATFORM-CATALOGS.md rule 9 keeps claude-opus-5 as an older fallback")
    check("`claude-sonnet-5`" in index, "PLATFORM-CATALOGS.md rule 9 keeps claude-sonnet-5 as an older fallback")

    codex = CODEX.read_text()
    check("GPT-6.3 Astra" in codex, "codex.md names GPT-6.3 Astra as the ceiling")
    check(ASTRA_SLUG in codex, "codex.md names gpt-6.3-astra")
    check(ASTRA_PRIOR in codex, "codex.md keeps gpt-6.2-astra as the prior slug")
    check(ASTRA_AFTER_SOL in codex, "codex.md passes Astra only after gpt-6.2-sol")
    check("GPT-6.2 Astra" not in codex, "codex.md does not keep GPT-6.2 Astra as the ceiling name")
    check(CODEX_HIGH in codex, "codex.md high rank 1 stays GPT-6.2 Sol")
    check(CODEX_MID in codex, "codex.md mid rank 1 stays GPT-6.1 Terra")
    check(CODEX_LOW in codex, "codex.md low rank 1 stays GPT-6 Luna")

    claude = (ROOT / "skills" / "concepts" / "platforms" / "claude-code.md").read_text()
    check(CLAUDE_OPUS in claude, "claude-code.md high prefer is Claude Opus 5.6")
    check(claude.count(CLAUDE_SONNET) == 2, "claude-code.md mid and low prefer Claude Sonnet 5.6")
    check("`claude-opus-5-6`" in claude, "claude-code.md names claude-opus-5-6")
    check("`claude-sonnet-5-6`" in claude, "claude-code.md names claude-sonnet-5-6")
    check("Sonnet 5.6 for Routine and Moderate" in claude, "claude-code.md cost split names Sonnet 5.6")
    check("Claude Opus 5.5" not in claude, "claude-code.md does not keep Claude Opus 5.5 as the prefer name")
    check("Claude Sonnet 5.5" not in claude, "claude-code.md does not keep Claude Sonnet 5.5 as the prefer name")

    for path in UNTOUCHED:
        text = path.read_text()
        check("gpt-6.3-astra" not in text, f"{path.name} does not gain gpt-6.3-astra")
        check("gpt-6.2-astra" not in text, f"{path.name} does not gain gpt-6.2-astra")

    cursor = (ROOT / "skills" / "concepts" / "platforms" / "cursor.md").read_text()
    check("claude-opus-5-6" not in cursor, "cursor.md does not gain claude-opus-5-6")
    check("claude-sonnet-5-6" not in cursor, "cursor.md does not gain claude-sonnet-5-6")
    check("claude-opus-5-6" not in CODEX.read_text(), "codex.md does not gain claude-opus-5-6")
    check("claude-sonnet-5-6" not in CODEX.read_text(), "codex.md does not gain claude-sonnet-5-6")

    for path in CLOSED:
        text = path.read_text()
        check("gemini-4-carbon" not in text, f"{path.name} does not gain gemini-4-carbon")
        check("gemini-4-neon" not in text, f"{path.name} does not gain gemini-4-neon")
        check("gemini-helium" not in text, f"{path.name} does not gain gemini-helium")
        check("Gemini Helium" not in text, f"{path.name} does not gain Gemini Helium")
        check("MAI Code 2" not in text, f"{path.name} does not gain MAI Code 2")
        check("Gemini 4 Argon" not in text, f"{path.name} does not name Argon as a Copilot ceiling")

    install = INSTALL.read_text()
    check(
        "GPT-6.1 Terra for moderate work" in install,
        "copilot install extract names GPT-6.1 Terra for moderate work",
    )
    check("GPT-5.6 Terra" not in install, "copilot install extract omits GPT-5.6 Terra")

    if errors:
        print(f"\n{errors} check(s) failed.")
        return 1
    print("\nCopilot catalogue lock passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
