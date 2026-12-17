#!/usr/bin/env bash
# PreToolUse hook (Edit|Write|NotebookEdit): blocks an edit that would leave more than 10
# uncommitted files in a git repo (CLAUDE.md: max 10 per commit). Files already changed can still
# be edited; only a new one past the limit is refused. Outside a git repo it does nothing.
limit=10

input=$(cat)
file=$(printf '%s' "$input" | sed -n 's/.*"\(file_path\|notebook_path\)" *: *"\([^"]*\)".*/\2/p' | head -n1)
[ -n "$file" ] || exit 0

dir=$(dirname "$file")
while [ ! -d "$dir" ]; do dir=$(dirname "$dir"); done # a new file's folder may not exist yet
root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0

changed=$(git -C "$root" status --porcelain --untracked-files=all | sed 's/^.. //; s/.* -> //; s/^"//; s/"$//')
rel=${file#"$root"/}
printf '%s\n' "$changed" | grep -qxF -- "$rel" && exit 0 # already part of this batch

count=$(printf '%s\n' "$changed" | grep -c .)
if [ "$count" -ge "$limit" ]; then
  echo "Batch limit: $count files already changed in $root, max $limit per commit. Stop here, hand the user the commit for this batch, and wait until they have reviewed and committed it." >&2
  exit 2
fi
exit 0
