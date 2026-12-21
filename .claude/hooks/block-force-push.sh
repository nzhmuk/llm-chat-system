#!/usr/bin/env bash
# Pre-tool hook: block a force-push to master or main. Reads the tool-call JSON on stdin.
# Only exit code 2 blocks, so this script must never exit with another code on a force-push.
command -v jq >/dev/null || { echo "block-force-push: jq is not installed, so this check is skipped." >&2; exit 0; }
input="$(cat)"
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // ""')"
# Drop the quote marks, so a quoted branch name cannot hide from the patterns below.
cmd="${cmd//\"/}"
cmd="${cmd//\'/}"
dir="$(printf '%s' "$input" | jq -r '.cwd // "."')"
branch="$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null)"

push='(^|[[:space:]])git([[:space:]]+[^[:space:]]+)*[[:space:]]+push([[:space:]]|$)'
force='[[:space:]](--force[^[:space:]]*|-[[:alnum:]]*f[[:alnum:]]*|[+][^[:space:]]+)([[:space:]]|$)'
protected='(^|[[:space:]:+]|refs/heads/)(master|main)([[:space:]]|$)'

# Check each command of a chain (a && b; c | d) on its own.
while IFS= read -r part; do
  printf '%s' "$part" | grep -Eq "$push"  || continue
  printf '%s' "$part" | grep -Eq "$force" || continue
  # Count the branches named: the words after push that are not options, less the remote.
  read -ra words <<<"$part"
  refs=0
  seen_push=0
  for word in "${words[@]}"; do
    if [ "$seen_push" -eq 0 ]; then
      [ "$word" = push ] && seen_push=1
      continue
    fi
    # Skip options, and HEAD, which names the checked-out branch again.
    case "$word" in -*|HEAD) continue ;; esac
    refs=$((refs + 1))
  done
  [ "$refs" -gt 0 ] && refs=$((refs - 1))
  # A force-push that names no branch pushes the checked-out one.
  if printf '%s' "$part" | grep -Eq "$protected" \
    || { [ "$refs" -eq 0 ] && { [ "$branch" = master ] || [ "$branch" = main ]; }; }; then
    echo "Blocked by block-force-push: a force-push to master or main is not allowed. Push a branch and open a PR instead." >&2
    exit 2
  fi
done < <(printf '%s\n' "$cmd" | tr ';&|' '\n\n\n')
exit 0
