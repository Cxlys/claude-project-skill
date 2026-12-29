#!/bin/sh
# Checks the project instruction and memory files. Prints FAIL lines with the fix.
cd "$(dirname "$0")/.." || exit 2
n=0
fail() { echo "FAIL $1"; n=$((n + 1)); }
report() { # count the FAIL lines printed by awk
  [ -z "$1" ] && return
  echo "$1"
  n=$((n + $(printf '%s\n' "$1" | wc -l)))
}
max_lines() {
  c=$(wc -l < "$1" | tr -d ' ')
  [ "$c" -le "$2" ] || fail "$1: $c lines, limit $2. $3"
}

for f in AGENTS.md CLAUDE.md docs/STATE.md docs/DECISIONS.md; do
  [ -f "$f" ] || fail "$f: missing. Create it."
done
for f in AGENTS.md CLAUDE.md docs/STATE.md docs/DECISIONS.md docs/LESSONS.md; do
  [ -f "$f" ] || continue
  report "$(awk -v f="$f" '/\{\{/ { print "FAIL " f ":" NR ": unfilled {{placeholder}}. Fill it in or delete the line." }' "$f")"
done

[ ! -f AGENTS.md ] || max_lines AGENTS.md 50 "Cut what the code already shows."
[ ! -f CLAUDE.md ] || tr -d '\r' < CLAUDE.md | grep -Fxq '@AGENTS.md' ||
  fail "CLAUDE.md: add a line containing only @AGENTS.md so Claude loads the shared instructions."

if [ -f docs/STATE.md ]; then
  max_lines docs/STATE.md 40 "Rewrite it to fit one screen. Git keeps the history."
  tr -d '\r' < docs/STATE.md | grep -Eq '^Updated: [0-9]{4}-[0-9]{2}-[0-9]{2}$' ||
    fail "docs/STATE.md: add a line 'Updated: YYYY-MM-DD'."
  for h in "Done" "In progress" "Next" "Blocked"; do
    tr -d '\r' < docs/STATE.md | grep -Fxq "## $h" || fail "docs/STATE.md: add the heading '## $h'."
  done
fi

if [ -f docs/DECISIONS.md ]; then
  report "$(tr -d '\r' < docs/DECISIONS.md | awk '
    function bad(line, msg) { print "FAIL docs/DECISIONS.md:" line ": " msg }
    function finish(  i) {
      if (!start) return
      for (i = 1; i <= 5; i++) if (!(names[i] in seen)) bad(start, "add \"- " names[i] ": ...\" to this decision.")
    }
    BEGIN {
      split("Caused by|Why|Alternatives|Affects|Status", names, "|")
      date = "[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]"
    }
    /^## / {
      finish(); start = NR; split("", seen)
      title = substr($0, 4); titles[title] = 1
      if (title !~ "^" date ": .") { bad(NR, "write the heading as \"## YYYY-MM-DD: decision\"."); next }
      day = substr(title, 1, 10)
      if (last != "" && day > last) bad(NR, "newer than the entry above. Put the newest first.")
      last = day; next
    }
    start && /^- [A-Z][a-z ]*: *[^ ]/ {
      key = substr($0, 3); sub(/:.*/, "", key); seen[key] = 1
      if (key == "Status") {
        value = $0; sub(/^- Status: */, "", value)
        if (value ~ "^replaced by " date ": .") { target[NR] = substr(value, 13) }
        else if (value != "active") bad(NR, "status must be \"active\" or \"replaced by YYYY-MM-DD: decision\".")
      }
    }
    END {
      finish()
      for (l in target) if (!(target[l] in titles)) bad(l, "no decision is titled \"" target[l] "\".")
    }')"
  # Compare with the last commit: only Status lines may change.
  old=$(git show HEAD:./docs/DECISIONS.md 2>/dev/null | tr -d '\r' | grep -v -e '^- Status:' -e '^[[:space:]]*$')
  if [ -n "$old" ]; then
    report "$(tr -d '\r' < docs/DECISIONS.md | OLD="$old" awk '
      { now[$0] = 1 }
      END {
        c = split(ENVIRON["OLD"], was, "\n")
        for (i = 1; i <= c; i++) if (!(was[i] in now))
          print "FAIL docs/DECISIONS.md: restore \"" was[i] "\". Add a new decision and change only the old Status."
      }')"
  fi
fi

if [ -f docs/LESSONS.md ]; then
  report "$(tr -d '\r' < docs/LESSONS.md | awk '
    function bad(line, msg) { print "FAIL docs/LESSONS.md:" line ": " msg }
    function finish() {
      if (!start) return
      if (!why) bad(start, "add \"  - Why: ...\" under this lesson.")
      if (!evidence) bad(start, "add \"  - Evidence: commit, test or command result\" under this lesson.")
      if (!source) bad(start, "add \"  - Source: agent or person, YYYY-MM-DD\" under this lesson.")
      start = 0
    }
    /^## / { finish(); topic = 1; next }
    /^- / {
      finish(); start = NR; why = evidence = source = 0
      if (!topic) bad(NR, "put lessons under a \"## Topic\" heading.")
      if ($0 !~ /^- Do: .+ Avoid: ./) bad(NR, "write the lesson as \"- Do: ... Avoid: ...\".")
      next
    }
    /^ +- Why: ./ { why = 1 }
    /^ +- Evidence: ./ { evidence = 1 }
    /^ +- Source: .+, [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/ { source = 1 }
    END { finish() }')"
fi

for d in docs .claude; do
  [ -d "$d" ] || continue
  report "$(find "$d" -type d -empty | sed 's/^/FAIL /; s/$/: empty folder. Remove it until it is needed./')"
done

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  for f in CLAUDE.local.md .claude/settings.local.json .env; do
    git check-ignore -q "$f" || fail "$f: not ignored by Git. Add it to .gitignore, and untrack it if it was committed."
  done
else
  echo "SKIP Git ignore rules and decision history (not a Git repository)"
fi

if [ "$n" -eq 0 ]; then echo "PASS 0 problems"; else echo "FAIL $n problems"; exit 1; fi
