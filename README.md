# freconn

*French + reconnaissance: it recognizes you.*

An agentic French tutor that lives inside your AI assistant. It memorizes your weaknesses, adapts every session to you, and builds a learning path that no app or human tutor can replicate.

---

## The problem

You passed your French exam. You can read Le Monde. But you still fumble irregular verb stems in conversation, and you know it.

You open Duolingo. It gives you "La pomme est rouge." You close Duolingo.

You book an italki session. The tutor is warm and encouraging. You have a nice conversation. Next week, they ask the same ice-breaker questions. They don't remember that you've been struggling with the subjunctive for three months. You're paying $30/hour for someone to wing it.

The real problem is simple: **apps don't know you, and humans don't remember you.**

## What freconn does differently

freconn is an AI skill — a set of instructions that turns Claude into a private French tutor with persistent memory. When you type `/freconn`, here's what happens:

**Session 1:**

```
> /freconn

Bienvenue ! I'm your French tutor. Let's find out where you are.

I'll ask you 5 questions of increasing difficulty — just answer
naturally, and I'll calibrate from there.

1. Comment tu t'appelles ?
```

It runs a diagnostic. Not "pick your level from a dropdown" — it tests you across conjugation, grammar, vocabulary, comprehension, and production independently. Because being C1 in reading doesn't mean you're C1 in conjugation.

**Session 10:**

```
> /freconn

Salut Tiger. Ça fait 3 jours — your streak is at 8.

Last time you nailed the imparfait but missed 3 irregular stems
with -oir verbs (pouvoir, vouloir, devoir). I assigned homework
on those three.

Let's check: pouvoir, nous — in the present tense?
```

It remembers. It checks your homework. It doesn't ask "what do you want to practice today?" — it already knows what you need.

**Session 30:**

```
> /freconn

Your -oir verb scores went from 40% to 82% over the last 3 weeks.
Let's push to the next level.

I found this headline from Le Monde:
"Les négociations climatiques reprennent à Bruxelles"

What does 'reprennent' mean here, and what tense is it?
```

It tracks long-term trends, promotes you when you're ready, and pulls in real content when textbook sentences stop being useful.

## How it works

freconn maintains a student profile at `~/.freconn/progress.json` that tracks:

- **Per-skill levels** — conjugation, grammar, vocabulary, comprehension, production (each calibrated independently from your performance, not self-reported)
- **Conjugation patterns** — separate tracking for -er, -ir, -re, -oir, reflexive, être auxiliary verbs (because you might ace regular -er but fail -oir)
- **Vocabulary** — per-word stats: how many times seen, how many times correct, when last reviewed
- **Error log** — your last 100 mistakes, tagged by grammar rule. When the same error appears 3+ times, it becomes a targeted drill
- **Homework** — assigned at end of session, checked at start of next
- **Who you are** — your background, interests, profession, goals. A tech worker gets different example sentences than a literature student

## Modes

```
/freconn                          Auto-pick (reads your profile, chooses what you need most)
/freconn conjugation [tense]      Verb conjugation drills
/freconn grammar [topic]          Rule learning + structured exercises
/freconn vocab [theme]            Vocabulary acquisition + spaced review
/freconn conversation             Scenario-based dialogue practice
/freconn translation              Bidirectional EN/FR translation
/freconn error-correction         Spot and fix mistakes in French text
/freconn review                   See your full progress profile
```

No mode specified = the skill decides. It uses weighted random selection — weaker skills appear more often, but you still get variety. You never grind the same topic three sessions in a row.

## Feedback that doesn't kill motivation

Every language app faces the same dilemma: correct too much and the student shuts down; correct too little and they practice errors.

freconn uses an escalation ladder:

| Occurrence | Response |
|---|---|
| 1st mistake | Gentle recast: "Ah, tu **es** allé au marché ? [être + allé — aller uses être]" |
| 2nd same mistake | Same approach — student may self-correct |
| 3rd same mistake | Explicit mini-lesson: "Let's pause — aller is one of the DR MRS VANDERTRAMP verbs..." |
| Still recurring | Becomes homework + next session's focus |

In conversation mode, corrections are batched every 3-4 exchanges. Always paired with something positive. End-of-session summary is 3 items max: one thing you did well, one focus area, one homework assignment.

## Installation

### Claude Code

```bash
# Symlink (recommended)
ln -s /path/to/freconn ~/.claude/skills/freconn

# Or copy
cp -r /path/to/freconn ~/.claude/skills/freconn
```

### Claude Desktop / Other AI Harnesses

Copy the `freconn/` directory to your harness's skill directory. The skill is self-contained — `SKILL.md` is the entry point, everything else is reference data.

### Verify

```bash
# Start a session
/freconn

# Check your progress anytime
/freconn review

# Or from the command line
./bin/progress.sh summary
```

## Project structure

```
freconn/
├── SKILL.md                          # Core skill — frontmatter + teaching instructions
├── reference/
│   ├── grammar/                      # Conjugation tables, tense rules, grammar rules
│   ├── vocabulary/                   # A1-C2 themed word lists (~850 words)
│   ├── exercises/                    # Conversation prompts, drills, translation sets
│   └── frequency/                    # Word frequency data (drives curriculum sequencing)
├── bin/
│   └── progress.sh                   # CLI helper for student profile
└── README.md
```

## Roadmap

- **v1** — Core loop, 6 practice modes, student profile, frequency-driven curriculum, homework system
- **v2** — Session diary (skill writes teaching notes), self-correcting strategy (detects when an approach isn't working and switches), real French content via web search
- **v3** — Strategy adaptation engine (learns which teaching methods work best for each student)

## Philosophy

A great tutor does three things: remembers what you got wrong, knows what to work on next, and makes you feel like you're getting somewhere. Most apps do zero of these. freconn does all three.

It's not an app. It's not a chatbot. It's a skill — lightweight, portable, agentic. It lives where you already work, launches in a second, and picks up exactly where you left off.

*Bonne continuation.*
