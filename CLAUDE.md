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

## Frequency Data

`reference/frequency/` contains JSON files sourced from established French corpus research (Lexique 3, subtitle corpora):
- `verbs.json` (~150 entries) — rank, group, pattern, auxiliary, past participle
- `nouns.json` (~300 entries) — rank, gender, level
- `adjectives.json` (~120 entries) — rank, feminine form, irregular flag
- `adverbs.json` (~60 entries) — rank, level

These drive the A1-B1 curriculum. B2+ content is AI-generated based on the student's profile.

## Editing Guidelines

- Progress schema changes must be reflected in SKILL.md (Section 2), `bin/progress.sh`, and README.
- Reference files (grammar/vocabulary/exercises) are markdown tables. Keep under 200 lines each.
- Frequency data is JSON. Accuracy is critical — wrong genders or auxiliaries cause wrong teaching.
- The student profile schema in SKILL.md Section 2 is the source of truth.

## Testing

1. Symlink to `~/.claude/skills/freconn`
2. Invoke with `/freconn`
3. Test all modes: conjugation, grammar, vocab, conversation, translation, error-correction
4. Test progress persistence: run session, exit, start new session — verify homework check
5. Test auto-pick: run `/freconn` with no mode, verify it picks based on profile weaknesses
