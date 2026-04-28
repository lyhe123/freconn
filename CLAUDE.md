# CLAUDE.md

## Project

French Tutor Skill — an interactive French language tutor for AI coding assistants.

## Structure

- `SKILL.md` — Main skill file. YAML frontmatter defines metadata; markdown body defines teaching behavior.
- `reference/` — Structured reference data (grammar, vocabulary, exercises). Read on demand by the skill, not loaded wholesale.
- `bin/progress.sh` — Shell helper for reading/writing `~/.french-tutor/progress.json`.

## Editing Guidelines

- **SKILL.md** is the core. All teaching logic is expressed as natural language instructions.
- **Reference files** are data, not prose. Keep them as structured tables under 200 lines each.
- **No gstack dependencies.** This skill must remain portable across Claude Code, Claude Desktop, and other harnesses.
- **Accuracy matters.** All French content must be grammatically correct with proper accents.
- **Progress schema:** Changes to `progress.json` schema must be reflected in both SKILL.md section 5 and `bin/progress.sh`.

## Testing

1. Symlink to `~/.claude/skills/french-tutor`
2. Invoke with `/french-tutor` or natural language triggers
3. Test all four modes: conversation, grammar, vocab, translation
4. Test progress persistence: run session, exit, start new session
