# Platform: GitHub Copilot

Disclosed from [PLATFORM-CATALOGS.md](../PLATFORM-CATALOGS.md). Load only when this harness is detected.

Copilot exposes a multi-vendor picker. Prefer the same category logic; use the
IDs the Copilot agent / IDE model picker accepts. **Never** pick Claude Fable 5
or Claude Haiku.

When the harness exposes a `model` parameter on sub-agent / Task calls, pass
an explicit catalog slug on every spawn of every type. Never omit `model` and
never pass `inherit` — omission lets the platform pick an off-catalog default.

**Cost split:** Luna for Routine; GPT-6.1 Terra for Moderate; Grok, then GPT-6.2 Sol, for Demanding.
Gemini 4 Neon is the preferred capability ceiling. Opus 5.6 and GPT-6.3 Astra
remain ceilings: choose Opus only after Grok or GPT-6.2 Sol is insufficient on
the same package. Pass `gpt-6.3-astra` only after `gpt-6.2-sol` is insufficient.
`gpt-6.2-astra` is the prior slug.

**Harness enum.** Pass a slug from the ranked rows below that the harness
accepts. If no catalog slug is in the enum, keep the work on the manager.

## High-capability (ranked)

| Rank | Provider | Model | Prefer |
|------|----------|-------|--------|
| 1 | xAI | Grok 4.7 | efficient frontier pick |
| 2 | OpenAI | GPT-6.2 Sol | efficient OpenAI demanding pick (`gpt-6.2-sol`); fallback `gpt-6.1-sol` |
| 3 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); fallback `gemini-4-carbon` |
| 4 | Anthropic | Claude Opus 5.6 | ceiling after Gemini 4 Neon is insufficient |

## Mid-capability (ranked)

| Rank | Provider | Model | Prefer |
|------|----------|-------|--------|
| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra`; efficient workhorse |
| 2 | Google | Gemini Helium | `gemini-helium`; when GPT-6.1 Terra is absent |
| 3 | OpenAI | GPT-6 Sol | when GPT-6.1 Terra and Gemini Helium are absent |
| 4 | Anthropic | Claude Sonnet 5.6 | when the OpenAI and Google rows are absent |

## Low-capability (ranked)

| Rank | Provider | Model | Prefer |
|------|----------|-------|--------|
| 1 | OpenAI | GPT-6 Luna | value worker |
