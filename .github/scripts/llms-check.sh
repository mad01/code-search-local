#!/bin/bash
# llms.txt is the docs index agents and LLM crawlers read. A doc with no line
# there is invisible to them, and a link to a moved file is dead: fail on
# either.
#
# Run from the repo root, by `make llms` and by CI. The ::error lines become
# annotations on a pull request and are plain output locally.
set -euo pipefail

fail=0
for f in *.md docs/*.md docs/adr/*.md; do
  case "$f" in AGENTS.md | CLAUDE.md | CHANGELOG.md | SECURITY.md) continue ;; esac
  grep -qF "/main/${f})" llms.txt || { echo "::error file=llms.txt::${f} has no line in llms.txt"; fail=1; }
done
while IFS= read -r p; do
  [ -e "$p" ] || { echo "::error file=llms.txt::llms.txt links to ${p}, which does not exist"; fail=1; }
done < <(grep -o '/main/[^)]*' llms.txt | sed 's|^/main/||')
exit "$fail"
