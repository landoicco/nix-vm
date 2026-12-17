#!/usr/bin/env bash
# Flags likely-sensitive strings in changed or new Markdown files. Exit 1 if any match.
pattern='[0-9]{12}|AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}|([0-9]{1,3}\.){3}[0-9]{1,3}|/home/|arn:aws'

found=0
while read -r file; do
  [ -f "$file" ] || continue
  grep -HnE "$pattern" "$file" && found=1
done < <(git status --porcelain --untracked-files=all -- '*.md' | awk '{print $NF}')

exit "$found"
