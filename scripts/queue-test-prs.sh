#!/usr/bin/env bash
# Create N branches off origin/main, each touching its own file in custom-images/app/, and open a PR for each.
# Usage: scripts/queue-test-prs.sh <prefix> [count=5]   -> prints the PR numbers, one per line
set -euo pipefail
prefix=${1:?usage: $0 <prefix> [count]}; count=${2:-5}
start=$(git rev-parse --abbrev-ref HEAD)
git fetch -q origin main
for i in $(seq 1 "$count"); do
  b="$prefix-$i"
  git switch -q -C "$b" origin/main
  echo "$b $(date -u +%FT%TZ)" > "custom-images/app/$b.txt"
  git add "custom-images/app/$b.txt"
  git commit -q -m "queue test: $b"
  git push -q -u origin "$b" 2>/dev/null
  gh pr create -B main -H "$b" -t "queue test $b" -b "Queue test PR ($b)" 2>/dev/null | sed 's|.*/||'
done
git switch -q "$start"
