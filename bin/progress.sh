#!/usr/bin/env bash
# progress.sh — Read/write learner progress for french-tutor skill
# State file: ~/.french-tutor/progress.json

set -euo pipefail

PROGRESS_DIR="$HOME/.french-tutor"
PROGRESS_FILE="$PROGRESS_DIR/progress.json"

usage() {
  cat <<'EOF'
Usage: progress.sh <command> [args...]

Commands:
  init <name> <level>          Create a new progress file
  read                         Print current progress JSON
  summary                      Print human-readable summary
  set <key> <value>            Set a top-level key (name, level, etc.)
  update-session               Increment session count, update date & streak
  update-grammar <topic> <score>  Update grammar score (0.0-1.0) for a topic
  add-vocab <status> <word>    Add word to mastered|learning|new list
  move-vocab <word> <from> <to>  Move word between vocab lists
  add-weak <area>              Add a weak area
  remove-weak <area>           Remove a weak area
  reset                        Delete progress file
EOF
}

ensure_file() {
  if [[ ! -f "$PROGRESS_FILE" ]]; then
    echo "Error: No progress file found. Run 'progress.sh init <name> <level>' first." >&2
    exit 1
  fi
}

cmd_init() {
  local name="${1:?Name required}"
  local level="${2:?Level required (A1/A2/B1/B2/C1/C2)}"
  local today
  today=$(date +%Y-%m-%d)

  mkdir -p "$PROGRESS_DIR"
  cat > "$PROGRESS_FILE" <<INIT
{
  "name": "$name",
  "level": "$level",
  "sessions": 1,
  "lastSession": "$today",
  "grammar": {},
  "vocabulary": {
    "mastered": [],
    "learning": [],
    "new": []
  },
  "weakAreas": [],
  "streakDays": 1,
  "completedLessons": []
}
INIT
  echo "Progress initialized for $name at level $level"
}

cmd_read() {
  ensure_file
  cat "$PROGRESS_FILE"
}

cmd_summary() {
  ensure_file
  python3 -c "
import json, sys
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
print(f\"Learner: {p['name']}\")
print(f\"Level: {p['level']}\")
print(f\"Sessions: {p['sessions']}\")
print(f\"Streak: {p['streakDays']} day(s)\")
print(f\"Last session: {p['lastSession']}\")
vm = len(p['vocabulary'].get('mastered', []))
vl = len(p['vocabulary'].get('learning', []))
vn = len(p['vocabulary'].get('new', []))
print(f\"Vocabulary: {vm} mastered, {vl} learning, {vn} new\")
if p.get('grammar'):
    print('Grammar scores:')
    for topic, score in sorted(p['grammar'].items()):
        bar = '#' * int(score * 10) + '.' * (10 - int(score * 10))
        print(f'  {topic}: [{bar}] {score:.0%}')
if p.get('weakAreas'):
    print(f\"Weak areas: {', '.join(p['weakAreas'])}\")
"
}

cmd_set() {
  ensure_file
  local key="${1:?Key required}"
  local value="${2:?Value required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
try:
    p['$key'] = json.loads('$value')
except (json.JSONDecodeError, ValueError):
    p['$key'] = '$value'
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f'Set $key = $value')
"
}

cmd_update_session() {
  ensure_file
  python3 -c "
import json
from datetime import date, timedelta
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
today = date.today()
last = date.fromisoformat(p['lastSession'])
if last == today:
    pass  # same day, just increment sessions
elif last == today - timedelta(days=1):
    p['streakDays'] += 1
elif last < today - timedelta(days=1):
    p['streakDays'] = 1
p['sessions'] += 1
p['lastSession'] = str(today)
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f\"Session updated. Sessions: {p['sessions']}, Streak: {p['streakDays']}\")
"
}

cmd_update_grammar() {
  ensure_file
  local topic="${1:?Topic required}"
  local score="${2:?Score required (0.0-1.0)}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
old = p['grammar'].get('$topic', None)
new_score = float('$score')
if old is not None:
    p['grammar']['$topic'] = round((old + new_score) / 2, 2)
else:
    p['grammar']['$topic'] = new_score
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f\"Grammar '$topic': {p['grammar']['$topic']}\")
"
}

cmd_add_vocab() {
  ensure_file
  local status="${1:?Status required (mastered|learning|new)}"
  local word="${2:?Word required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
if '$word' not in p['vocabulary']['$status']:
    p['vocabulary']['$status'].append('$word')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f\"Added '$word' to $status\")
"
}

cmd_move_vocab() {
  ensure_file
  local word="${1:?Word required}"
  local from="${2:?From status required}"
  local to="${3:?To status required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
if '$word' in p['vocabulary']['$from']:
    p['vocabulary']['$from'].remove('$word')
if '$word' not in p['vocabulary']['$to']:
    p['vocabulary']['$to'].append('$word')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f\"Moved '$word' from $from to $to\")
"
}

cmd_add_weak() {
  ensure_file
  local area="${1:?Area required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
if '$area' not in p['weakAreas']:
    p['weakAreas'].append('$area')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
"
}

cmd_remove_weak() {
  ensure_file
  local area="${1:?Area required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
if '$area' in p['weakAreas']:
    p['weakAreas'].remove('$area')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
"
}

cmd_reset() {
  rm -f "$PROGRESS_FILE"
  echo "Progress file deleted."
}

# --- Main ---
command="${1:-}"
shift || true

case "$command" in
  init)            cmd_init "$@" ;;
  read)            cmd_read ;;
  summary)         cmd_summary ;;
  set)             cmd_set "$@" ;;
  update-session)  cmd_update_session ;;
  update-grammar)  cmd_update_grammar "$@" ;;
  add-vocab)       cmd_add_vocab "$@" ;;
  move-vocab)      cmd_move_vocab "$@" ;;
  add-weak)        cmd_add_weak "$@" ;;
  remove-weak)     cmd_remove_weak "$@" ;;
  reset)           cmd_reset ;;
  *)               usage ;;
esac
