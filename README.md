# French Tutor Skill

An interactive French language tutor skill for Claude Code, Claude Desktop, and other AI harnesses that support skills.

## Features

- **All CEFR levels (A1-C2)** — Adapts difficulty to the learner's proficiency
- **Four teaching modes:**
  - **Conversation** — Immersive dialogue practice with inline corrections
  - **Grammar** — Structured lessons with conjugation tables and exercises
  - **Vocabulary** — Themed word sets with quizzes and spaced repetition
  - **Translation** — Bidirectional EN/FR translation drills
- **Progress tracking** — Remembers your level, scores, vocab mastery, and streak across sessions
- **Bundled reference data** — Grammar tables, 800+ vocabulary words, and pre-written exercises

## Installation

### Claude Code

```bash
# Option 1: Symlink (recommended for development)
ln -s ~/Documents/french-tutor-skill ~/.claude/skills/french-tutor

# Option 2: Copy
cp -r ~/Documents/french-tutor-skill ~/.claude/skills/french-tutor
```

### Claude Desktop / Other Harnesses

Copy the `french-tutor-skill/` directory to your harness's skill directory. The skill is self-contained — `SKILL.md` is the entry point, reference files provide structured data.

## Usage

Invoke the skill by saying any of:

- "I want to learn French"
- "Practice French with me"
- "French grammar lesson"
- "Help me with French vocabulary"
- "Translate this to French"

Or use the slash command: `/french-tutor`

### In-session commands

| Command | Action |
|---------|--------|
| `conversation` | Start conversation practice |
| `grammar` | Start a grammar lesson |
| `vocab` | Start vocabulary building |
| `translate` | Start translation exercises |
| `review` / `progress` | See your progress summary |
| `easier` / `harder` | Adjust difficulty |
| `done` / `finish` | End session and save progress |

## Progress Data

Progress is stored at `~/.french-tutor/progress.json`. The `bin/progress.sh` helper provides CLI access:

```bash
./bin/progress.sh summary          # View progress
./bin/progress.sh read             # Raw JSON
./bin/progress.sh reset            # Start over
```

## Structure

```
french-tutor-skill/
├── SKILL.md                          # Main skill (frontmatter + instructions)
├── reference/
│   ├── grammar/                      # Conjugation tables, tense rules, grammar rules
│   ├── vocabulary/                   # A1-C2 themed word lists
│   └── exercises/                    # Conversation prompts, drills, translation sets
└── bin/
    └── progress.sh                   # Progress read/write helper
```
