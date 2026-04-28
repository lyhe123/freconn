# CLAUDE.md

## Project

**freconn** — an agentic French tutor skill for Claude Code, Claude Desktop, and other AI harnesses.

The name: French + reconnaissance (recognition, memory, adaptation).

## Structure

- `SKILL.md` — Core skill file. YAML frontmatter defines metadata; markdown body defines all teaching logic.
- `reference/` — Structured reference data (grammar, vocabulary, exercises, frequency). Read on demand, not loaded wholesale.
- `bin/progress.sh` — CLI helper for reading/writing `~/.freconn/progress.json`.

## Key Design Principles

- **No single global level.** Student has per-dimension effective levels (conjugation, grammar, vocab, comprehension, production), calibrated from performance.
- **Conjugation tracked by verb pattern group** (-er, -ir with -iss-, -ir no -iss-, -re, -oir, être auxiliary, reflexive).
- **Feedback escalation ladder:** recast+bracket → recast+bracket → explicit mini-lesson → homework. Never correct every error. Never dump all feedback at session end.
- **Agentic, not workflow.** The skill reads state, makes decisions, adapts mid-session. It's not a fixed sequence of steps.
- **Portability.** No gstack dependencies. Works on any AI harness that supports skills.
- **Accuracy.** All French content must be grammatically correct with proper accents.

## Editing Guidelines

- Progress schema changes must be reflected in SKILL.md, `bin/progress.sh`, and README.
- Reference files are data (structured tables), not prose. Keep under 200 lines each.
- Frequency data in `reference/frequency/` is JSON. Sourced from established corpus data.

## Testing

1. Symlink to `~/.claude/skills/freconn`
2. Invoke with `/freconn`
3. Test all modes: conjugation, grammar, vocab, conversation, translation, error-correction
4. Test progress persistence: run session, exit, start new session — verify homework check
5. Test auto-pick: run `/freconn` with no mode, verify it picks based on profile weaknesses
