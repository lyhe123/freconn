#!/usr/bin/env bash
# progress.sh — Read/write learner progress for freconn
# State file: ~/.freconn/progress.json

set -euo pipefail

PROGRESS_DIR="$HOME/.freconn"
PROGRESS_FILE="$PROGRESS_DIR/progress.json"

usage() {
  cat <<'EOF'
Usage: progress.sh <command> [args...]

Commands:
  init <name>                  Create a new progress file with full v1 schema
  read                         Print current progress JSON
  summary                      Print human-readable progress summary
  set <key> <value>            Set a top-level key
  update-session               Increment session count, update date & streak
  update-level <dim> <score>   Update score for a dimension (conjugation/grammar/vocabulary/comprehension/production)
  update-pattern <pat> <score> Update conjugation pattern score
  update-grammar <topic> <score> Update grammar topic score
  update-vocab <word> <action> Update vocabulary (seen|correct|add <level>)
  add-error <json>             Append to error log (auto-trims to 100)
  homework                     Show current homework assignment
  set-homework <json>          Set homework (JSON string)
  clear-homework               Clear homework
  errors                       Show error pattern analysis
  reset                        Delete progress file
EOF
}

ensure_file() {
  if [[ ! -f "$PROGRESS_FILE" ]]; then
    echo "Error: No progress file found. Run 'progress.sh init <name>' first." >&2
    exit 1
  fi
}

cmd_init() {
  local name="${1:?Name required}"
  local today
  today=$(date +%Y-%m-%d)

  mkdir -p "$PROGRESS_DIR"
  python3 -c "
import json
profile = {
    'personal': {
        'name': '$name',
        'background': '',
        'profession': '',
        'interests': [],
        'goals': '',
        'native_language': '',
        'notes': ''
    },
    'levels': {
        'conjugation':   {'effective_level': 'A1', 'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'grammar':       {'effective_level': 'A1', 'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'vocabulary':    {'effective_level': 'A1', 'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'comprehension': {'effective_level': 'A1', 'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'production':    {'effective_level': 'A1', 'score': 0.0, 'attempts': 0, 'lastPracticed': None}
    },
    'conjugation_patterns': {
        '1st_regular_er':  {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        '2nd_ir_with_iss': {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        '3rd_ir_no_iss':   {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        '3rd_re':          {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        '3rd_oir':         {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'etre_auxiliary':  {'score': 0.0, 'attempts': 0, 'lastPracticed': None},
        'reflexive':       {'score': 0.0, 'attempts': 0, 'lastPracticed': None}
    },
    'grammar_topics': {},
    'vocabulary': {},
    'errorLog': [],
    'homework': None,
    'sessions': {
        'total': 1,
        'lastDate': '$today',
        'streakDays': 1,
        'recentModes': []
    },
    'completedLessons': []
}
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(profile, f, indent=2, ensure_ascii=False)
print(f'Profile initialized for $name')
"
}

cmd_read() {
  ensure_file
  cat "$PROGRESS_FILE"
}

cmd_summary() {
  ensure_file
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)

name = p['personal']['name']
s = p['sessions']
print(f\"=== {name}'s French Profile — {s['total']} sessions ===\")
print(f\"Streak: {s['streakDays']} day(s) | Last session: {s['lastDate']}\")
print()

# Levels
print('LEVELS')
for dim, data in p['levels'].items():
    score = data['score']
    level = data['effective_level']
    bar = '#' * int(score * 10) + '.' * (10 - int(score * 10))
    print(f'  {dim:15s} [{bar}] {score:5.0%}  {level}')
print()

# Conjugation patterns
print('CONJUGATION PATTERNS')
for pat, data in p['conjugation_patterns'].items():
    score = data['score']
    bar = '#' * int(score * 10) + '.' * (10 - int(score * 10))
    label = 'mastered' if score >= 0.85 else ('focus' if score < 0.4 else '')
    extra = f'  <- {label}' if label else ''
    print(f'  {pat:18s} [{bar}] {score:5.0%}{extra}')
print()

# Vocabulary
vocab = p.get('vocabulary', {})
mastered = sum(1 for v in vocab.values() if isinstance(v, dict) and v.get('correct', 0) >= 2)
learning = sum(1 for v in vocab.values() if isinstance(v, dict) and 0 < v.get('correct', 0) < 2)
new_w = sum(1 for v in vocab.values() if isinstance(v, dict) and v.get('correct', 0) == 0)
print(f'VOCABULARY: {mastered} mastered | {learning} learning | {new_w} new')
print()

# Error patterns
errors = p.get('errorLog', [])
if errors:
    from collections import Counter
    rules = Counter(e.get('rule', 'unknown') for e in errors[-20:])
    print('ERROR PATTERNS (last 20)')
    for rule, count in rules.most_common(5):
        print(f'  {rule}: {count} occurrences')
else:
    print('No errors logged yet.')
print()

# Homework
hw = p.get('homework')
if hw:
    print(f\"HOMEWORK: {hw.get('type', '')} — {hw.get('topic', '')} ({', '.join(hw.get('items', []))})\")
    print(f\"  {hw.get('instruction', '')}\")
else:
    print('No homework assigned.')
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
print(f'Set $key')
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
last = date.fromisoformat(p['sessions']['lastDate']) if p['sessions']['lastDate'] else None
if last == today:
    pass
elif last == today - timedelta(days=1):
    p['sessions']['streakDays'] += 1
else:
    p['sessions']['streakDays'] = 1
p['sessions']['total'] += 1
p['sessions']['lastDate'] = str(today)
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f\"Session updated. Total: {p['sessions']['total']}, Streak: {p['sessions']['streakDays']}\")
"
}

cmd_update_level() {
  ensure_file
  local dim="${1:?Dimension required (conjugation/grammar/vocabulary/comprehension/production)}"
  local score="${2:?Score required (0.0-1.0)}"
  python3 -c "
import json
from datetime import date
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
dim = '$dim'
new_score = float('$score')
d = p['levels'][dim]
if d['attempts'] > 0:
    d['score'] = round((d['score'] * min(d['attempts'], 19) + new_score) / min(d['attempts'] + 1, 20), 3)
else:
    d['score'] = new_score
d['attempts'] += 1
d['lastPracticed'] = str(date.today())
# Level calibration
if d['score'] > 0.85:
    levels = ['A1','A2','B1','B2','C1','C2']
    idx = levels.index(d['effective_level'])
    if idx < len(levels) - 1:
        d['effective_level'] = levels[idx + 1]
        print(f'Promoted {dim} to {d[\"effective_level\"]}!')
elif d['score'] < 0.4 and d['attempts'] >= 5:
    levels = ['A1','A2','B1','B2','C1','C2']
    idx = levels.index(d['effective_level'])
    if idx > 0:
        d['effective_level'] = levels[idx - 1]
        print(f'Adjusted {dim} down to {d[\"effective_level\"]}')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f'{dim}: score={d[\"score\"]:.0%}, level={d[\"effective_level\"]}')
"
}

cmd_update_pattern() {
  ensure_file
  local pat="${1:?Pattern required}"
  local score="${2:?Score required (0.0-1.0)}"
  python3 -c "
import json
from datetime import date
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
d = p['conjugation_patterns']['$pat']
new_score = float('$score')
if d['attempts'] > 0:
    d['score'] = round((d['score'] * min(d['attempts'], 19) + new_score) / min(d['attempts'] + 1, 20), 3)
else:
    d['score'] = new_score
d['attempts'] += 1
d['lastPracticed'] = str(date.today())
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f'Pattern $pat: {d[\"score\"]:.0%}')
"
}

cmd_update_grammar() {
  ensure_file
  local topic="${1:?Topic required}"
  local score="${2:?Score required (0.0-1.0)}"
  python3 -c "
import json
from datetime import date
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
if '$topic' not in p['grammar_topics']:
    p['grammar_topics']['$topic'] = {'score': 0.0, 'attempts': 0, 'lastPracticed': None}
d = p['grammar_topics']['$topic']
new_score = float('$score')
if d['attempts'] > 0:
    d['score'] = round((d['score'] * min(d['attempts'], 19) + new_score) / min(d['attempts'] + 1, 20), 3)
else:
    d['score'] = new_score
d['attempts'] += 1
d['lastPracticed'] = str(date.today())
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f'Grammar $topic: {d[\"score\"]:.0%}')
"
}

cmd_update_vocab() {
  ensure_file
  local word="${1:?Word required}"
  local action="${2:?Action required (seen|correct|add)}"
  local level="${3:-A1}"
  python3 -c "
import json
from datetime import date
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
word = '$word'
action = '$action'
if word not in p['vocabulary']:
    p['vocabulary'][word] = {'seen': 0, 'correct': 0, 'lastSeen': None, 'level': '$level'}
v = p['vocabulary'][word]
if action == 'seen':
    v['seen'] += 1
    v['lastSeen'] = str(date.today())
elif action == 'correct':
    v['correct'] += 1
    v['seen'] += 1
    v['lastSeen'] = str(date.today())
elif action == 'add':
    v['lastSeen'] = str(date.today())
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
status = 'mastered' if v['correct'] >= 2 else 'learning' if v['correct'] > 0 else 'new'
print(f'{word}: seen={v[\"seen\"]}, correct={v[\"correct\"]} ({status})')
"
}

cmd_add_error() {
  ensure_file
  local error_json="${1:?Error JSON required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
error = json.loads('$error_json')
p['errorLog'].append(error)
if len(p['errorLog']) > 100:
    p['errorLog'] = p['errorLog'][-100:]
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print(f'Error logged ({len(p[\"errorLog\"])} total)')
"
}

cmd_homework() {
  ensure_file
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
hw = p.get('homework')
if hw:
    print(f\"Type: {hw.get('type', 'N/A')}\")
    print(f\"Topic: {hw.get('topic', 'N/A')}\")
    print(f\"Items: {', '.join(hw.get('items', []))}\")
    print(f\"Focus: {hw.get('focus', 'N/A')}\")
    print(f\"Instruction: {hw.get('instruction', 'N/A')}\")
    print(f\"If failed: {hw.get('strategy_if_failed', 'N/A')}\")
else:
    print('No homework assigned.')
"
}

cmd_set_homework() {
  ensure_file
  local hw_json="${1:?Homework JSON required}"
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
p['homework'] = json.loads('$hw_json')
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print('Homework set.')
"
}

cmd_clear_homework() {
  ensure_file
  python3 -c "
import json
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
p['homework'] = None
with open('$PROGRESS_FILE', 'w') as f:
    json.dump(p, f, indent=2, ensure_ascii=False)
print('Homework cleared.')
"
}

cmd_errors() {
  ensure_file
  python3 -c "
import json
from collections import Counter
with open('$PROGRESS_FILE') as f:
    p = json.load(f)
errors = p.get('errorLog', [])
if not errors:
    print('No errors logged yet.')
else:
    recent = errors[-20:]
    rules = Counter(e.get('rule', 'unknown') for e in recent)
    print(f'Error analysis (last {len(recent)} of {len(errors)} total):')
    print()
    for rule, count in rules.most_common(10):
        bar = '#' * count
        alert = ' <-- pattern detected!' if count >= 3 else ''
        print(f'  {rule:25s} [{bar}] {count}{alert}')
    print()
    print('Most recent errors:')
    for e in errors[-5:]:
        print(f\"  {e.get('date','?')} | {e.get('mode','?')} | '{e.get('input','')}' -> '{e.get('correct','')}' ({e.get('rule','')})\")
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
  init)              cmd_init "$@" ;;
  read)              cmd_read ;;
  summary)           cmd_summary ;;
  set)               cmd_set "$@" ;;
  update-session)    cmd_update_session ;;
  update-level)      cmd_update_level "$@" ;;
  update-pattern)    cmd_update_pattern "$@" ;;
  update-grammar)    cmd_update_grammar "$@" ;;
  update-vocab)      cmd_update_vocab "$@" ;;
  add-error)         cmd_add_error "$@" ;;
  homework)          cmd_homework ;;
  set-homework)      cmd_set_homework "$@" ;;
  clear-homework)    cmd_clear_homework ;;
  errors)            cmd_errors ;;
  reset)             cmd_reset ;;
  *)                 usage ;;
esac
