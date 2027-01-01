#!/bin/sh
# project-start verifier.
# Usage: sh tools/verify.sh --target DIR     (or: sh tools/verify.sh DIR)
#
# Runs mechanical checks over the files listed in DIR/project/.installed and
# prints PASS, FAIL, SKIP or NOTE per check: leftover tokens, ADAPT callouts and
# <placeholders>, paths, keys, links, shell syntax, the hook test, JSON, the
# push flag and the git rule against the recorded merge mode, a calendar date on
# every kill line, and the Append
# lines of each installed module (a line changed or removed on purpose is only a
# NOTE). Exit code 1 when any check fails.
# POSIX sh, no network. Works with GNU and BSD tools and Git Bash.

set -u

die() {
  printf 'verify: %s\n' "$1" >&2
  exit 2
}

ROOT=$(cd "$(dirname "$0")/.." && pwd) || die "cannot find the project-start folder"

TARGET=""
while [ $# -gt 0 ]; do
  case $1 in
    --target)
      [ $# -ge 2 ] || die "--target needs a folder"
      TARGET=$2
      shift 2
      ;;
    -h | --help)
      printf 'Usage: sh tools/verify.sh --target DIR\n'
      exit 0
      ;;
    -*) die "unknown argument: $1" ;;
    *)
      TARGET=$1
      shift
      ;;
  esac
done

[ -n "$TARGET" ] || die "usage: sh tools/verify.sh --target DIR"
[ -d "$TARGET" ] || die "no such folder: $TARGET"
TARGET=$(cd "$TARGET" && pwd) || die "cannot enter $TARGET"
cd "$TARGET" || die "cannot enter $TARGET"
[ -f project/.installed ] || die "project/.installed is missing: run tools/install.sh first"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/ps-verify.XXXXXX") || die "cannot create a temp folder"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM

FAILS=0
CHECKS=0

# present: listed files that exist on disk (CR stripped, blanks dropped).
tr -d '\r' <project/.installed | grep -v '^$' >"$TMP/listed"
: >"$TMP/present"
MISSING=0
while IFS= read -r rel; do
  if [ -f "$rel" ]; then
    printf '%s\n' "$rel" >>"$TMP/present"
  else
    MISSING=$((MISSING + 1))
  fi
done <"$TMP/listed"

# report NAME FILE: FAIL with the lines in FILE, or PASS when FILE is empty.
report() {
  CHECKS=$((CHECKS + 1))
  if [ -s "$2" ]; then
    FAILS=$((FAILS + 1))
    printf 'FAIL  %s\n' "$1"
    head -n 10 "$2" | sed 's/^/        /'
    n=$(wc -l <"$2" | tr -d ' ')
    if [ "$n" -gt 10 ]; then
      printf '        ... %s more\n' $((n - 10))
    fi
  else
    printf 'PASS  %s\n' "$1"
  fi
}

# note PASSNAME NOTENAME FILE: NOTE with the lines in FILE, or PASS when FILE is empty. A note never fails the run.
note() {
  CHECKS=$((CHECKS + 1))
  if [ -s "$3" ]; then
    printf 'NOTE  %s\n' "$2"
    head -n 10 "$3" | sed 's/^/        /'
    n=$(wc -l <"$3" | tr -d ' ')
    if [ "$n" -gt 10 ]; then
      printf '        ... %s more\n' $((n - 10))
    fi
  else
    printf 'PASS  %s\n' "$1"
  fi
}

skip() {
  CHECKS=$((CHECKS + 1))
  printf 'SKIP  %s (%s)\n' "$1" "$2"
}

# scan NAME PATTERN: extended-regex search over every present file.
scan() {
  : >"$TMP/out"
  while IFS= read -r rel; do
    grep -nHIE -e "$2" -- "$rel" >>"$TMP/out" 2>/dev/null
  done <"$TMP/present"
  report "$1" "$TMP/out"
}

printf 'Verifying %s (%s files listed, %s present)\n\n' "$TARGET" "$(wc -l <"$TMP/listed" | tr -d ' ')" "$(wc -l <"$TMP/present" | tr -d ' ')"

scan "no leftover {{TOKEN}}" '\{\{[A-Z][A-Z_]*\}\}'
scan "no leftover > ADAPT callout" '^(# )?> ADAPT'
scan "no absolute home paths" '(/Users/|/home/)[A-Za-z0-9_.-]|[A-Za-z]:\\Users\\'
scan "no key-shaped strings" 'sk-[A-Za-z0-9_-]{20,}|sk_(live|test)_[A-Za-z0-9]{16,}|github_pat_[A-Za-z0-9_]{20,}|gh[pousr]_[A-Za-z0-9]{36}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|xox[abprs]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----'

# Placeholders such as <amount per month> or <Item> in installed project/ files and CLAUDE.md. HTML tags and <https:...>
# links are not placeholders, and files whose name starts with an underscore are templates that stay as they are.
: >"$TMP/out"
grep -E '^project/.*\.md$|^CLAUDE\.md$' "$TMP/present" | grep -v '/_[^/]*$' >"$TMP/projmd"
while IFS= read -r rel; do
  grep -noE '<[A-Za-z][^<>]*>' -- "$rel" 2>/dev/null |
    grep -vE '^[0-9]+:<(br|p|b|i|em|strong|code|pre|kbd|details|summary|sup|sub|img|a|hr|ul|ol|li|div|span|table|tr|td|th|h[1-6])( [^<>]*)?/?>$' |
    grep -vE '^[0-9]+:<https?:' |
    sed "s|^|$rel:|" >>"$TMP/out"
done <"$TMP/projmd"
report "no leftover <placeholder> in project/ files and CLAUDE.md" "$TMP/out"

# The merge mode: the one in working-agreement.md, else the one recorded in project/.mode.
MODEWORD='(solo|orchestrator|human-review|issues-only)'
mode=""
if grep -qx 'project/working-agreement.md' "$TMP/present"; then
  mode=$(grep -iE 'in force' project/working-agreement.md | grep -oE "\`$MODEWORD\`" | head -n 1 | tr -d '\`')
  [ -n "$mode" ] || mode=$(grep -iE 'merge mode' project/working-agreement.md | grep -oE "\`$MODEWORD\`" | head -n 1 | tr -d '\`')
fi
if [ -z "$mode" ] && [ -f project/.mode ]; then
  mode=$(tr -d '\r' <project/.mode | head -n 1 | tr -d ' ')
fi
if [ -n "$mode" ]; then
  if [ "$mode" = solo ]; then want=1; else want=0; fi
fi

# The push flag in the guard matches the merge mode.
if grep -qx '.claude/hooks/guard.sh' "$TMP/present"; then
  flag=$(grep -E '^ALLOW_DEFAULT_BRANCH_PUSH=[01]$' .claude/hooks/guard.sh | head -n 1 | sed 's/.*=//')
  : >"$TMP/out"
  if [ -z "$mode" ]; then
    skip "guard push flag matches the merge mode" "no merge mode recorded in project/working-agreement.md yet"
  elif [ -z "$flag" ]; then
    printf 'no ALLOW_DEFAULT_BRANCH_PUSH=0 or =1 line in .claude/hooks/guard.sh\n' >"$TMP/out"
    report "guard push flag matches the merge mode" "$TMP/out"
  else
    [ "$flag" = "$want" ] || printf 'merge mode %s needs ALLOW_DEFAULT_BRANCH_PUSH=%s, the guard has %s\n' "$mode" "$want" "$flag" >"$TMP/out"
    report "guard push flag matches the merge mode" "$TMP/out"
  fi
else
  skip "guard push flag matches the merge mode" "guard.sh not installed"
fi

# The git rule matches the merge mode: its first line names solo or review.
if grep -qx '.claude/rules/git.md' "$TMP/present"; then
  : >"$TMP/out"
  if [ -z "$mode" ]; then
    skip "git rule matches the merge mode" "no merge mode recorded"
  else
    if [ "$mode" = solo ]; then gitwant='# Git (solo)'; else gitwant='# Git (review)'; fi
    gitfirst=$(head -n 1 .claude/rules/git.md | tr -d '\r')
    [ "$gitfirst" = "$gitwant" ] || printf 'merge mode %s needs a git rule that starts "%s", the file starts "%s"\n' "$mode" "$gitwant" "$gitfirst" >"$TMP/out"
    report "git rule matches the merge mode" "$TMP/out"
  fi
else
  skip "git rule matches the merge mode" "no .claude/rules/git.md installed"
fi

# Every kill line in the brief has a read date that is a day in the calendar. A section without a table (a private or
# learning project) needs one dated review. Rows that still hold placeholders are left to the placeholder check.
if grep -qx 'project/brief.md' "$TMP/present"; then
  TODAY=$(date +%Y-%m-%d)
  tr -d '\r' <project/brief.md | awk -v today="$TODAY" '
    function day(s) { return match(s, /20[0-9][0-9]-[01][0-9]-[0-3][0-9]/) ? substr(s, RSTART, RLENGTH) : "" }
    /^## / { p = ($0 ~ /^## +(Kill lines|Review)/); if (p) seen = 1; next }
    !p { next }
    # The first row of a table is its heading, and names the column that holds the date.
    !/^\|/ { table = 0 }
    /^\|/ {
      cells = $0; gsub(/\\\|/, " ", cells); n = split(cells, c, "|")
      if (!table) {
        table = 1; col = 0
        for (i = 1; i <= n; i++) if (tolower(c[i]) ~ /read date/) col = i
        next
      }
      if ($0 ~ /^\|[-:| \t]+$/) next
      if ($0 ~ /<[A-Za-z]/ || $0 ~ /YYYY-MM-DD/) { raw = 1; next }
      rows++
      d = day(col ? c[col] : $0)
      if (d == "") { undated++; line[undated] = $0 } else if (d <= today) print "DUE " $0
      next
    }
    /^\*.*\*$/ { next }
    # A sentence with a day counts only where no table does: the dated review of a private or learning project.
    day($0) > review { review = day($0); said = $0 }
    END {
      if (raw && !rows) { print "RAW"; exit }
      if (!seen) { print "BAD project/brief.md has no Kill lines or Review section"; exit }
      if (!rows) {
        if (review == "") print "BAD no kill line and no dated review in project/brief.md"
        else if (review <= today) print "DUE " said
        exit
      }
      for (i = 1; i <= undated; i++) print "BAD no day in the calendar: " line[i]
    }
  ' >"$TMP/kill"
  if grep -q '^RAW' "$TMP/kill"; then
    skip "every kill line has a read date" "project/brief.md is not filled yet"
  else
    sed -n 's/^BAD //p' "$TMP/kill" >"$TMP/out"
    report "every kill line has a read date" "$TMP/out"
    sed -n 's/^DUE //p' "$TMP/kill" >"$TMP/out"
    note "no kill line is waiting to be read" "a read date has come: read the line and log the decision" "$TMP/out"
  fi
else
  skip "every kill line has a read date" "project/brief.md not installed"
fi

# Every ## Append line of each installed module is present.
section() {
  tr -d '\r' <"$1" | awk -v want="$2" '
    /^#/ {
      if (p) exit
      t = $0
      sub(/^#+[ \t]*/, "", t)
      sub(/[ \t]+$/, "", t)
      if (tolower(t) == tolower(want)) p = 1
      next
    }
    p {
      low = tolower($0)
      if (low ~ /^[*_ ]*(skip when|trigger|adds)[*_ ]*:/) exit
      if ($0 ~ /[^ \t]/) print
    }
  '
}
trim() {
  printf '%s' "$1" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}
if [ -f project/.modules ]; then
  : >"$TMP/out"
  NAPP=0
  tr -d '\r' <project/.modules | grep -v '^$' >"$TMP/mods"
  while IFS= read -r m; do
    mf=$ROOT/modules/$m/MODULE.md
    [ -f "$mf" ] || continue
    section "$mf" Append >"$TMP/append"
    while IFS= read -r line; do
      line=$(trim "$line")
      line=${line#- }
      case $line in
        *'|'*) ;;
        *) continue ;;
      esac
      p=$(trim "${line%%|*}")
      t=$(trim "${line#*|}")
      p=${p#\`}
      p=${p%\`}
      [ -n "$p" ] && [ -n "$t" ] || continue
      # A missing file is a dropped file; an unmerged copy is reported elsewhere.
      [ -f "$p" ] || continue
      [ -e "$p.project-start" ] && continue
      NAPP=$((NAPP + 1))
      case $p in
        .gitignore | */.gitignore) want=$t ;;
        *) want="- $t" ;;
      esac
      tr -d '\r' <"$p" | grep -qxF -- "$want" || printf '%s (module %s): not found as installed: "%s"\n' "$p" "$m" "$want" >>"$TMP/out"
    done <"$TMP/append"
  done <"$TMP/mods"
  # A line the agent filled, adapted or deleted on purpose is not a failure.
  note "module Append lines are present ($NAPP checked)" "module Append lines not found as installed: changed or removed on purpose?" "$TMP/out"
else
  skip "module Append lines are present" "no project/.modules (installed by an older version)"
fi

# Unmerged .project-start files.
: >"$TMP/out"
while IFS= read -r rel; do
  [ -e "$rel.project-start" ] && printf '%s.project-start\n' "$rel" >>"$TMP/out"
done <"$TMP/listed"
report "no unmerged .project-start file" "$TMP/out"

# Broken relative markdown links.
: >"$TMP/out"
grep '\.md$' "$TMP/present" >"$TMP/mdfiles"
while IFS= read -r rel; do
  d=$(dirname "$rel")
  grep -o ']([^)]*)' "$rel" 2>/dev/null | sed 's/^](//; s/)$//' >"$TMP/links"
  while IFS= read -r l; do
    l=${l%% *}
    l=${l%%#*}
    case $l in
      '' | http:* | https:* | mailto:* | /* | *'{{'*) continue ;;
    esac
    [ -e "$d/$l" ] || printf '%s -> %s\n' "$rel" "$l" >>"$TMP/out"
  done <"$TMP/links"
done <"$TMP/mdfiles"
report "markdown links resolve" "$TMP/out"

# Shell scripts parse.
: >"$TMP/out"
grep '\.sh$' "$TMP/present" >"$TMP/shfiles"
if [ -s "$TMP/shfiles" ]; then
  while IFS= read -r rel; do
    if ! err=$(sh -n "$rel" 2>&1); then
      printf '%s: %s\n' "$rel" "$err" >>"$TMP/out"
    fi
  done <"$TMP/shfiles"
  report "shell scripts parse (sh -n)" "$TMP/out"
else
  skip "shell scripts parse (sh -n)" "no .sh files installed"
fi

# Hook test.
if grep -qx '.claude/hooks/guard.test.sh' "$TMP/present"; then
  CLAUDE_PROJECT_DIR=$TARGET
  export CLAUDE_PROJECT_DIR
  printf 'Running the hook test (it can take a few minutes)...\n'
  hooktest=.claude/hooks/guard.test.sh
  if grep -qx 'ALLOW_DEFAULT_BRANCH_PUSH=1' .claude/hooks/guard.sh 2>/dev/null; then
    # The test builds its own solo variant from a guard with the flag at 0,
    # so run it against a copy of the installed guard with the flag reset.
    mkdir -p "$TMP/hooks"
    cp .claude/hooks/guard.test.sh "$TMP/hooks/guard.test.sh"
    sed 's/^ALLOW_DEFAULT_BRANCH_PUSH=1$/ALLOW_DEFAULT_BRANCH_PUSH=0/' .claude/hooks/guard.sh >"$TMP/hooks/guard.sh"
    hooktest=$TMP/hooks/guard.test.sh
  fi
  sh "$hooktest" </dev/null >"$TMP/hooktest" 2>&1
  rc=$?
  if [ "$rc" -eq 0 ]; then
    : >"$TMP/out"
  else
    {
      printf 'guard.test.sh exited with code %s\n' "$rc"
      tail -n 10 "$TMP/hooktest"
    } >"$TMP/out"
  fi
  report "hook test passes" "$TMP/out"
  if [ "$rc" -eq 0 ]; then
    printf '        %s\n' "$(tail -n 1 "$TMP/hooktest")"
  fi
else
  skip "hook test passes" "no .claude/hooks/guard.test.sh installed"
fi

# JSON files parse. Detect a working Python by running it: a name can exist as
# a Windows Store stub that does nothing.
PY=""
for c in python3 python py; do
  if "$c" -c 'import json' >/dev/null 2>&1; then
    PY=$c
    break
  fi
done
grep '\.json$' "$TMP/present" >"$TMP/jsonfiles"
if [ ! -s "$TMP/jsonfiles" ]; then
  skip "settings JSON parses" "no .json files installed"
elif [ -z "$PY" ]; then
  skip "settings JSON parses" "no working python3, python or py found"
else
  : >"$TMP/out"
  while IFS= read -r rel; do
    if ! err=$("$PY" -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$rel" 2>&1); then
      printf '%s: %s\n' "$rel" "$(printf '%s' "$err" | tail -n 1)" >>"$TMP/out"
    fi
  done <"$TMP/jsonfiles"
  report "settings JSON parses" "$TMP/out"
fi

printf '\n'
if [ "$MISSING" -gt 0 ]; then
  printf 'Note: %s listed files are not on disk (removed on purpose, or missing).\n' "$MISSING"
fi
if [ "$FAILS" -gt 0 ]; then
  printf '%s of %s checks failed.\n' "$FAILS" "$CHECKS"
  exit 1
fi
printf 'All %s checks passed or skipped.\n' "$CHECKS"
exit 0
