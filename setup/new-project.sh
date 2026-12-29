#!/bin/sh
# Usage: sh new-project.sh <project-folder>
set -eu
[ "$#" -eq 1 ] || { echo "Usage: sh new-project.sh <project-folder>" >&2; exit 2; }
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$1"
dest=$(CDPATH= cd -- "$1" && pwd)

for f in AGENTS.md CLAUDE.md docs/STATE.md docs/DECISIONS.md .claude/settings.json scripts/check-docs.sh; do
  if [ -e "$dest/$f" ] || [ -L "$dest/$f" ]; then
    echo "KEPT     $f (already exists, not changed)"
  else
    mkdir -p "$(dirname "$dest/$f")"
    cp "$here/template/$f" "$dest/$f"
    echo "CREATED  $f"
  fi
done

add_lines() { # <source> <target>: append only the missing lines
  touch "$dest/$2"
  while IFS= read -r line; do
    tr -d '\r' < "$dest/$2" | grep -Fxq -e "$line" && continue
    [ -z "$(tail -c 1 "$dest/$2")" ] || echo >> "$dest/$2"
    printf '%s\n' "$line" >> "$dest/$2"
    echo "ADDED    $2: $line"
  done < "$here/$1"
}
add_lines gitignore.txt .gitignore
add_lines gitattributes.txt .gitattributes
