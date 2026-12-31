@AGENTS.md

# Gemini-specific notes

Everything about how this repo works is in `AGENTS.md`, imported above. This file holds only what is
specific to Gemini tools (Gemini CLI, Gemini Code Assist, and Antigravity; ADR-0003). If a note
would also matter to another AI tool, it belongs in `AGENTS.md` instead.

Antigravity also reads `AGENTS.md` natively.

## Model tiers

Model tiers from [`AGENTS_delegation.md`](AGENTS_delegation.md) map to Gemini tiers using aliases
rather than versioned model IDs, so new releases need no edit here (ADR-0004):

| Tier | Gemini tier | Use it for |
|---|---|---|
| Fast, least expensive | `flash_lite` (Flash Lite) | Read-only search, file summaries, quick lookups |
| Balanced | `flash` (Flash) | Implementation and tests against a clear spec |
| Most capable | `pro` (Pro) | Architecture, ADRs, unclear bugs, fresh-context review, security triage |

## Settings and personal preferences

- Shared Gemini settings (if added) go in `.gemini/settings.json` and are changed through a PR,
  like code. Mirror the "Ask first" and secret-file rules from `AGENTS.md` and
  [`.claude/settings.json`](.claude/settings.json).
- Personal preferences stay out of the repo in `GEMINI.local.md`, `.gemini/settings.local.json`
  (both git-ignored), or user memory.
- To switch on [teaching mode](AGENTS_teaching.md) (ADR-0005), add a line saying "Use teaching
  mode from AGENTS_teaching.md" to your `GEMINI.local.md` or user memory.
