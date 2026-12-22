# Platform: General

Disclosed from [PLATFORM-CATALOGS.md](../PLATFORM-CATALOGS.md). Load when the
harness is unknown/incomplete, or is not Cursor / Claude Code / Codex / Copilot.

Map harness IDs onto the rows below; skip unavailable rows. Rank is efficiency
(capability per cost): Grok 4.7, GPT-6.2 Sol, and GPT-6.1 Terra before capability ceilings.
Hard exclusions (Fable 5, Haiku) live in the catalog index.

## High-capability (ranked)

| Rank | Provider | Model | Prefer / map to |
|------|----------|-------|-----------------|
| 1 | xAI | Grok 4.7 | `grok-4.7-high`, `grok-4.7`, `cursor-grok-4.6-high` |
| 2 | OpenAI | GPT-6.2 Sol | `gpt-6.2-sol`, `gpt-6.1-sol` |
| 3 | DeepSeek | DeepSeek V4-Pro | `deepseek-v4-pro`, `deepseek-chat` Pro equivalent |
| 4 | Z.ai | GLM-5.3 | `glm-5.3`, `glm-5.2` |
| 5 | Google | Gemini 4 Neon | preferred ceiling (`gemini-4-neon`); fallback `gemini-4-carbon` |
| 6 | Anthropic | Claude Opus 5.6 | `claude-opus-5-6`, `claude-opus-5-5`, `claude-opus-5` — ceiling; worse efficiency than Grok or GPT-6.2 Sol |
| 7 | Moonshot | Kimi K3 | `kimi-k3`, `kimi-k3-high`, K2.6 if K3 unavailable |

## Mid-capability (ranked)

| Rank | Provider | Model | Prefer / map to |
|------|----------|-------|-----------------|
| 1 | OpenAI | GPT-6.1 Terra | `gpt-6.1-terra` |
| 2 | Google | Gemini Helium | `gemini-helium`, `gemini-4-hydrogen` |
| 3 | OpenAI | GPT-6 Sol | `gpt-6-sol` |
| 4 | Anthropic | Claude Sonnet 5.6 | `claude-sonnet-5-6`, `sonnet`, `claude-sonnet-5-5`, `claude-sonnet-5` |
| 5 | Alibaba | Qwen3.8-Max | `qwen3.8-max`, `qwen3-coder` |
| 6 | Meta | Muse Spark 1.3 | `muse-spark-1.3`, `meta/muse-spark-1.3`, `llama-4-maverick` |

## Low-capability (ranked)

| Rank | Provider | Model | Prefer / map to |
|------|----------|-------|-----------------|
| 1 | OpenAI | GPT-6 Luna | `gpt-6-luna`, `gpt-5.6-luna` |
| 2 | Google | Gemini 3.5 Flash-Lite | `gemini-3.5-flash-lite`; `gemma-4` only if Flash-Lite unavailable |
| 3 | Cursor | Composer 2.5 | `composer-2.5` when exposed |
| 4 | MiniMax | MiniMax M3 | `minimax-m3` / latest MiniMax coding throughput SKU |

## Selection notes

1. Walk the category top-down; use the first model the harness exposes.
2. Do not start on Gemini 4 Neon, GPT-6.3 Astra, or Opus when Grok, GPT-6.2 Sol, or GPT-6.1 Terra is available. Astra (`gpt-6.3-astra`) only after `gpt-6.2-sol` is insufficient. `gpt-6.2-astra` is the prior Astra slug. `gpt-6.1-sol` is the prior slug on that high row.
3. If low has no row, use top mid for Routine, then escalate to high on failure.
4. One available model for the whole session → use it for manager and workers;
   still record difficulty.
5. Self-hosted open weights: treat GPU time as the price signal; stay on the
   highest-ranked available open model that fits hardware.
